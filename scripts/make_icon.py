#!/usr/bin/env python3
"""生成 App 图标：金毛（星星）的头 + 小星星。

输出 1024x1024、无 alpha 通道的 PNG 到
MaoHaiRiChang/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png
（与该目录 Contents.json 引用的文件名一致）。

图标 PNG 不进仓库（.gitignore 已忽略），CI 在 xcodebuild 前运行本脚本生成。
依赖 Pillow：pip install pillow
"""
import math
import os
import sys

try:
    from PIL import Image, ImageDraw
except ImportError:
    sys.exit("缺少 Pillow，请先运行: pip install pillow")

SIZE = 1024
SS = 4  # 超采样倍数，画完缩小抗锯齿
W = SIZE * SS


def s(v):
    return v * SS


def star_points(cx, cy, r_outer, r_inner, rotation=-math.pi / 2):
    pts = []
    for i in range(10):
        r = r_outer if i % 2 == 0 else r_inner
        a = rotation + i * math.pi / 5
        pts.append((s(cx + r * math.cos(a)), s(cy + r * math.sin(a))))
    return pts


def main():
    root0 = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    src_icon = os.path.join(root0, "MaoHaiRiChang", "Resources", "xingxing_icon.png")
    if os.path.exists(src_icon):
        from PIL import Image as _Image
        out0 = os.path.join(root0, "MaoHaiRiChang", "Assets.xcassets", "AppIcon.appiconset", "AppIcon-1024.png")
        os.makedirs(os.path.dirname(out0), exist_ok=True)
        _Image.open(src_icon).convert("RGB").resize((1024, 1024)).save(out0, "PNG")
        print(f"icon copied from real photo: {out0}")
        return

    img = Image.new("RGB", (W, W), (255, 243, 214))  # 奶油底
    d = ImageDraw.Draw(img)

    # 背景：柔和的暖色圆光晕
    d.ellipse([s(-260), s(-340), s(760), s(680)], fill=(255, 231, 184))
    d.ellipse([s(430), s(430), s(1300), s(1300)], fill=(255, 226, 170))

    # ---- 耳朵（深金色垂耳，先画在脸后面）----
    ear = (196, 128, 52)
    ear_dark = (170, 104, 38)
    # 左耳
    d.ellipse([s(168), s(300), s(430), s(800)], fill=ear)
    d.ellipse([s(205), s(360), s(385), s(760)], fill=ear_dark)
    # 右耳
    d.ellipse([s(594), s(300), s(856), s(800)], fill=ear)
    d.ellipse([s(639), s(360), s(819), s(760)], fill=ear_dark)

    # ---- 脸（金黄色）----
    face = (240, 178, 84)
    d.ellipse([s(252), s(190), s(772), s(830)], fill=face)
    # 头顶浅色毛
    d.ellipse([s(352), s(170), s(672), s(430)], fill=(248, 199, 116))

    # ---- 口鼻（浅奶油色）----
    muzzle = (255, 238, 205)
    d.ellipse([s(372), s(540), s(652), s(820)], fill=muzzle)

    # ---- 眼睛 ----
    eye = (62, 40, 24)
    for cx in (402, 622):
        d.ellipse([s(cx - 42), s(428), s(cx + 42), s(528)], fill=eye)
        d.ellipse([s(cx - 14), s(442), s(cx + 16), s(478)], fill=(255, 255, 255))
    # 眉毛小弧
    for cx in (402, 622):
        d.arc([s(cx - 62), s(372), s(cx + 62), s(452)], start=200, end=340,
              fill=(196, 128, 52), width=s(16))

    # ---- 鼻子 ----
    d.ellipse([s(452), s(576), s(572), s(668)], fill=(52, 36, 30))
    d.ellipse([s(478), s(590), s(524), s(620)], fill=(110, 84, 76))

    # ---- 嘴 + 舌头（开心笑）----
    d.arc([s(430), s(620), s(512), s(720)], start=15, end=165,
          fill=(120, 76, 40), width=s(14))
    d.arc([s(512), s(620), s(594), s(720)], start=15, end=165,
          fill=(120, 76, 40), width=s(14))
    # 舌头
    d.rounded_rectangle([s(462), s(690), s(562), s(826)], radius=s(50),
                        fill=(244, 130, 140))
    d.line([s(512), s(716), s(512), s(796)], fill=(222, 96, 110), width=s(10))

    # ---- 腮红 ----
    blush = (250, 176, 140)
    d.ellipse([s(296), s(548), s(396), s(618)], fill=blush)
    d.ellipse([s(628), s(548), s(728), s(618)], fill=blush)

    # ---- 小星星（星星的名字，右上角）----
    d.polygon(star_points(838, 196, 104, 44), fill=(255, 196, 48),
              outline=(232, 158, 24), width=s(8))
    d.polygon(star_points(168, 150, 52, 22), fill=(255, 214, 96))

    img = img.resize((SIZE, SIZE), Image.LANCZOS)
    assert img.mode == "RGB" and img.size == (SIZE, SIZE)

    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    out = os.path.join(
        root, "MaoHaiRiChang", "Assets.xcassets",
        "AppIcon.appiconset", "AppIcon-1024.png",
    )
    os.makedirs(os.path.dirname(out), exist_ok=True)
    img.save(out, "PNG")
    print(f"icon written: {out} ({os.path.getsize(out)} bytes)")


if __name__ == "__main__":
    main()
