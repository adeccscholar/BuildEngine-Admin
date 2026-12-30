// Copyright (c) 2026 adecc Systemhaus GmbH
// SPDX-License-Identifier: MIT

extern "C" {
#include <libavcodec/avcodec.h>
#include <libavdevice/avdevice.h>
#include <libavfilter/avfilter.h>
#include <libavformat/avformat.h>
#include <libavutil/avutil.h>
#include <libavutil/channel_layout.h>
#include <libavutil/error.h>
#include <libavutil/log.h>
#include <libavutil/mem.h>
#include <libswresample/swresample.h>
#include <libswscale/swscale.h>
}

#include <algorithm>
#include <array>
#include <cstdint>
#include <cstring>
#include <memory>
#include <print>
#include <span>
#include <string_view>

namespace {

struct TReader {
   std::span<std::uint8_t const> aData;
   std::size_t uOffset = 0;
   };

int ReadPacket(void* pOpaque, std::uint8_t* pBuffer, int iSize) {
   auto& theReader = *static_cast<TReader*>(pOpaque);
   if (iSize <= 0)
      return AVERROR_EOF;
   auto const uCount = std::min(static_cast<std::size_t>(iSize),
                                theReader.aData.size() - theReader.uOffset);
   if (uCount == 0)
      return AVERROR_EOF;
   std::memcpy(pBuffer, theReader.aData.data() + theReader.uOffset, uCount);
   theReader.uOffset += uCount;
   return static_cast<int>(uCount);
   }

bool HasProtocol(std::string_view svName, bool bOutput) {
   void* pOpaque = nullptr;
   while (auto const* szProtocol = avio_enum_protocols(&pOpaque, bOutput))
      if (svName == szProtocol)
         return true;
   return false;
   }

bool AudioPipeline() {
   // A deterministic 10 ms, 48 kHz, mono signed-16-bit PCM WAV.
   constexpr std::size_t uSamples = 480;
   std::array<std::uint8_t, 44 + uSamples * 2> aWave{};
   auto Write16 = [&aWave](std::size_t uOffset, std::uint16_t uValue) {
      for (std::size_t u = 0; u < 2; ++u)
         aWave[uOffset + u] = static_cast<std::uint8_t>(uValue >> (8 * u));
      };
   auto Write32 = [&aWave](std::size_t uOffset, std::uint32_t uValue) {
      for (std::size_t u = 0; u < 4; ++u)
         aWave[uOffset + u] = static_cast<std::uint8_t>(uValue >> (8 * u));
      };
   std::memcpy(aWave.data(), "RIFF", 4);
   Write32(4, static_cast<std::uint32_t>(aWave.size() - 8));
   std::memcpy(aWave.data() + 8, "WAVEfmt ", 8);
   Write32(16, 16);
   Write16(20, 1);
   Write16(22, 1);
   Write32(24, 48000);
   Write32(28, 96000);
   Write16(32, 2);
   Write16(34, 16);
   std::memcpy(aWave.data() + 36, "data", 4);
   Write32(40, static_cast<std::uint32_t>(uSamples * 2));
   for (std::size_t u = 0; u < uSamples; ++u)
      Write16(44 + u * 2, static_cast<std::uint16_t>(u * 20));

   TReader theReader{aWave};
   auto* pBuffer = static_cast<std::uint8_t*>(av_malloc(4096));
   if (!pBuffer)
      return false;
   auto* pContext = avio_alloc_context(pBuffer, 4096, 0, &theReader,
                                      ReadPacket, nullptr, nullptr);
   if (!pContext) {
      av_free(pBuffer);
      return false;
      }
   auto FreeIo = [](AVIOContext* pIo) {
      av_freep(&pIo->buffer);
      avio_context_free(&pIo);
      };
   std::unique_ptr<AVIOContext, decltype(FreeIo)> theIo(pContext, FreeIo);

   auto* pFormat = avformat_alloc_context();
   if (!pFormat)
      return false;
   pFormat->pb = theIo.get();
   pFormat->flags |= AVFMT_FLAG_CUSTOM_IO;
   auto const* pWav = av_find_input_format("wav");
   if (!pWav) {
      avformat_free_context(pFormat);
      return false;
      }
   if (avformat_open_input(&pFormat, nullptr, pWav, nullptr) < 0)
      return false;
   auto CloseInput = [](AVFormatContext* p) { avformat_close_input(&p); };
   std::unique_ptr<AVFormatContext, decltype(CloseInput)> theFormat(pFormat, CloseInput);
   if (avformat_find_stream_info(theFormat.get(), nullptr) < 0 || theFormat->nb_streams != 1)
      return false;
   auto const* pParameters = theFormat->streams[0]->codecpar;
   if (pParameters->codec_id != AV_CODEC_ID_PCM_S16LE || pParameters->sample_rate != 48000)
      return false;

   auto const* pDecoder = avcodec_find_decoder(pParameters->codec_id);
   if (!pDecoder)
      return false;
   auto FreeCodec = [](AVCodecContext* p) { avcodec_free_context(&p); };
   std::unique_ptr<AVCodecContext, decltype(FreeCodec)>
      theCodec(avcodec_alloc_context3(pDecoder), FreeCodec);
   auto FreePacket = [](AVPacket* p) { av_packet_free(&p); };
   std::unique_ptr<AVPacket, decltype(FreePacket)> thePacket(av_packet_alloc(), FreePacket);
   auto FreeFrame = [](AVFrame* p) { av_frame_free(&p); };
   std::unique_ptr<AVFrame, decltype(FreeFrame)> theFrame(av_frame_alloc(), FreeFrame);
   if (!theCodec || !thePacket || !theFrame ||
       avcodec_parameters_to_context(theCodec.get(), pParameters) < 0 ||
       avcodec_open2(theCodec.get(), pDecoder, nullptr) < 0 ||
       av_read_frame(theFormat.get(), thePacket.get()) < 0 ||
       avcodec_send_packet(theCodec.get(), thePacket.get()) < 0 ||
       avcodec_receive_frame(theCodec.get(), theFrame.get()) < 0)
      return false;
   if (theFrame->nb_samples != static_cast<int>(uSamples) ||
       theFrame->format != AV_SAMPLE_FMT_S16 || theFrame->ch_layout.nb_channels != 1)
      return false;

   SwrContext* pResample = nullptr;
   AVChannelLayout aMono = AV_CHANNEL_LAYOUT_MONO;
   auto const iAlloc = swr_alloc_set_opts2(&pResample, &aMono, AV_SAMPLE_FMT_S16, 16000,
                                          &theFrame->ch_layout, AV_SAMPLE_FMT_S16, 48000,
                                          0, nullptr);
   auto FreeResample = [](SwrContext* p) { swr_free(&p); };
   std::unique_ptr<SwrContext, decltype(FreeResample)> theResample(pResample, FreeResample);
   if (iAlloc < 0 || !theResample || swr_init(theResample.get()) < 0)
      return false;
   std::array<std::int16_t, 512> aPcm{};
   std::uint8_t* aOut[] = {reinterpret_cast<std::uint8_t*>(aPcm.data())};
   std::uint8_t const* aIn[] = {theFrame->extended_data[0]};
   auto const iFirst = swr_convert(theResample.get(), aOut, static_cast<int>(aPcm.size()),
                                   aIn, theFrame->nb_samples);
   if (iFirst <= 0 || iFirst >= static_cast<int>(aPcm.size()))
      return false;
   aOut[0] = reinterpret_cast<std::uint8_t*>(aPcm.data() + iFirst);
   auto const iFlushed = swr_convert(theResample.get(), aOut,
                                    static_cast<int>(aPcm.size()) - iFirst, nullptr, 0);
   return iFlushed >= 0 && iFirst + iFlushed == 160 &&
          std::any_of(aPcm.begin(), aPcm.begin() + 160, [](auto iValue) { return iValue != 0; });
   }

bool VideoScale() {
   // The padded buffers also satisfy swscale's SIMD over-read allowance.
   std::array<std::uint8_t, 64> aSrc{};
   std::array<std::uint8_t, 128> aDst{};
   for (std::size_t u = 0; u < 12; u += 3)
      aSrc[u] = 255;
   std::unique_ptr<SwsContext, decltype(&sws_freeContext)> theScale(
      sws_getContext(2, 2, AV_PIX_FMT_RGB24, 4, 4, AV_PIX_FMT_RGB24,
                     SWS_POINT, nullptr, nullptr, nullptr), sws_freeContext);
   if (!theScale)
      return false;
   std::uint8_t const* aSrcPlanes[4] = {aSrc.data()};
   std::uint8_t* aDstPlanes[4] = {aDst.data()};
   int const aSrcStride[4] = {6};
   int const aDstStride[4] = {12};
   return sws_scale(theScale.get(), aSrcPlanes, aSrcStride, 0, 2,
                    aDstPlanes, aDstStride) == 4 && aDst[0] == 255 &&
          aDst[1] == 0 && aDst[2] == 0 && aDst[45] == 255;
   }

} // namespace

int main() {
   av_log_set_level(AV_LOG_QUIET);
   bool bPassed = true;
   auto Check = [&bPassed](std::string_view svId, bool bOk, std::string_view svDetail) {
      std::println("SMOKE|CHECK|{}|{}|{}", svId, bOk ? "PASS" : "FAIL", svDetail);
      bPassed = bPassed && bOk;
      };
   Check("version", std::string_view(av_version_info()) == "8.1.4" &&
         avutil_version() == LIBAVUTIL_VERSION_INT &&
         avcodec_version() == LIBAVCODEC_VERSION_INT &&
         avformat_version() == LIBAVFORMAT_VERSION_INT &&
         avdevice_version() == LIBAVDEVICE_VERSION_INT &&
         avfilter_version() == LIBAVFILTER_VERSION_INT &&
         swresample_version() == LIBSWRESAMPLE_VERSION_INT &&
         swscale_version() == LIBSWSCALE_VERSION_INT, "all seven DLL/header version pairs");
   Check("license", std::string_view(avutil_license()) == "LGPL version 2.1 or later",
         "LGPL profile");
   bool const bNetwork = avformat_network_init() == 0;
   Check("network", bNetwork && HasProtocol("srt", false) && HasProtocol("srt", true) &&
         HasProtocol("https", false) && HasProtocol("rtmp", true), "SRT, HTTPS and RTMP protocols");
   if (bNetwork)
      avformat_network_deinit();
   Check("codecs", avcodec_find_decoder(AV_CODEC_ID_H264) &&
         avcodec_find_decoder(AV_CODEC_ID_AAC) && avcodec_find_encoder(AV_CODEC_ID_AAC) &&
         avcodec_find_encoder_by_name("libaom-av1") &&
         avcodec_find_encoder_by_name("libwebp") &&
         avcodec_find_encoder_by_name("libopenjpeg"),
         "H.264/AAC and managed AV1, WebP, JPEG 2000 codecs");
   Check("formats", av_find_input_format("mpegts") && av_guess_format("mpegts", nullptr, nullptr)
         && av_find_input_format("wav") && avfilter_get_by_name("anull"),
         "MPEG-TS, WAV and filter registration");
   Check("audio", AudioPipeline(), "in-memory WAV demux/decode and 48 to 16 kHz resampling");
   Check("video", VideoScale(), "RGB frame scaling");
   std::println("SMOKE|RESULT|{}|FFmpeg consumer", bPassed ? "PASS" : "FAIL");
   return bPassed ? 0 : 1;
   }
