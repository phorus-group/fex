// SPDX-License-Identifier: MIT
#pragma once

#include <array>
#include <FEXCore/fextl/string.h>
#include <winternl.h>

namespace FEX::Windows {
inline fextl::string ToAnsi(const UNICODE_STRING& Wide) {
  fextl::string Text(Wide.Length / sizeof(WCHAR) * 4, '\0');
  DWORD Size {};
  RtlUnicodeToMultiByteN(Text.data(), Text.size(), &Size, Wide.Buffer, Wide.Length);
  Text.resize(Size);
  return Text;
}

inline fextl::string GetExecutableFilePath() {
  std::array<WCHAR, PATH_MAX> Buf;
  UNICODE_STRING PathW {.Length = 0, .MaximumLength = Buf.size() * sizeof(WCHAR), .Buffer = Buf.data()};

  if (LdrGetDllFullName(nullptr, &PathW)) {
    return {};
  }

  return ToAnsi(PathW);
}

inline fextl::string GetSectionFilePath(uint64_t Address) {
  struct {
    MEMORY_SECTION_NAME Info;
    std::array<WCHAR, PATH_MAX> PathW;
  } Buffer;

  if (NtQueryVirtualMemory(NtCurrentProcess(), reinterpret_cast<void*>(Address), MemoryMappedFilenameInformation, &Buffer, sizeof(Buffer), NULL)) {
    return {};
  }

  return ToAnsi(Buffer.Info.SectionFileName);
}

inline std::string_view BaseName(std::string_view Path) {
  return Path.substr(Path.find_last_of('\\') + 1);
}
} // namespace FEX::Windows
