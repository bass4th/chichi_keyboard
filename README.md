# chichi 6

6키(3열 × 2행) 핸드와이어 매크로패드. nRF52840(nice!nano v2 호환) + ZMK v0.3.
[vostoklabs/chichi-handwire-numpad](https://github.com/vostoklabs/chichi-handwire-numpad) 기반.

제작·사용 가이드: https://devcafe.co.kr/w/Chichi_6_제작·사용_가이드

| 폴더 | 파일 | 설명 |
|---|---|---|
| `images/` | `chichi6-wiring.svg` | 배선도 (위에서 본 투시도, col2row) |
| `firmware/` | `chichi6.uf2` | 본 펌웨어 |
| | `settings_reset.uf2` | 블루투스 설정 초기화용 |
| | `chichi6.keymap` | 키맵 소스 |
| `stl/` | `numpad_mx_bottom.stl`, `numpad_mx_plate.stl` | MX 스위치용 바닥 / 상판 |
| | `numpad_choc_bottom.stl`, `numpad_choc_plate.stl` | Choc 스위치용 바닥 / 상판 |
| `cad/` | `numpad_case.scad` | OpenSCAD 케이스 모델 소스 |
