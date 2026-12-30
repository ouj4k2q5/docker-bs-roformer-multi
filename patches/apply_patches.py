#!/usr/bin/env python3
"""Apply local patches to the installed bs-roformer-infer package."""

import pathlib
import re
import sys

import bs_roformer

PKG_DIR = pathlib.Path(bs_roformer.__file__).parent


def patch_bs_roformer():
    path = PKG_DIR / "bs_roformer.py"
    text = path.read_text()
    old = "freqs = torch.stft(torch.randn(1, 4096), **self.stft_kwargs, return_complex = True).shape[1]"
    new = "freqs = torch.stft(torch.randn(1, 4096), **self.stft_kwargs, window = self.stft_window_fn(device = 'cpu'), return_complex = True).shape[1]"
    if old not in text:
        print("bs_roformer.py: target line not found", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old, new)
    path.write_text(text)
    print("bs_roformer.py: patched torch.stft window")


def patch_attend():
    path = PKG_DIR / "attend.py"
    text = path.read_text()

    # Add SDPBackend import after "import torch.nn.functional as F"
    import_line = "from torch.nn.attention import SDPBackend"
    if import_line not in text:
        text = text.replace(
            "import torch.nn.functional as F\n",
            "import torch.nn.functional as F\nfrom torch.nn.attention import SDPBackend\n",
        )
        print("attend.py: added SDPBackend import")

    # Replace the deprecated context manager block
    old_block = """        with torch.backends.cuda.sdp_kernel(**self.cuda_config._asdict()):
            out = F.scaled_dot_product_attention(q, k, v, dropout_p = dropout_p)

        return out"""

    new_block = """        backends = []
        if self.cuda_config.enable_flash:
            backends.append(SDPBackend.FLASH_ATTENTION)
        if self.cuda_config.enable_math:
            backends.append(SDPBackend.MATH)
        if self.cuda_config.enable_mem_efficient:
            backends.append(SDPBackend.EFFICIENT_ATTENTION)
        with torch.nn.attention.sdpa_kernel(backends):
            out = F.scaled_dot_product_attention(q, k, v, dropout_p = dropout_p)

        return out"""

    if old_block not in text:
        print("attend.py: target block not found", file=sys.stderr)
        sys.exit(1)
    text = text.replace(old_block, new_block)
    path.write_text(text)
    print("attend.py: replaced sdp_kernel with sdpa_kernel")


if __name__ == "__main__":
    patch_bs_roformer()
    patch_attend()
