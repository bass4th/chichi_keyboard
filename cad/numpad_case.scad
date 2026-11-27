// 6-key numpad case (draft v0.5: 상판 스위치 홀 안쪽 래치 홈 추가, groove_on/groove_h/groove_out)
// 3d-print-design 스킬 기준: FDM, 노즐 0.4mm, 레이어 0.2mm, PLA/PETG
//
// 사용법:
//   openscad -D 'part="bottom"' -o bottom.stl numpad_case.scad
//   openscad -D 'part="plate"'  -o plate.stl  numpad_case.scad
//   part="both" 는 확인용 분해도 (출력용 아님)
//   상판은 윗면이 베드에 닿는 방향으로 출력 (MCU 눌림 기둥이 위로 섬)
//   조립: 출력한 상판을 좌우로(책장 넘기듯) 뒤집어 얹는다. 위아래로 뒤집으려면 -D 'flip_axis="x"'
//   시험 조각: part="test_hole" (스위치 홀 1개, switch 변수 따름), part="test_boss" (삽입너트 보스 1개)
//   스위치 전환: -D 'switch="choc"'  (기본 "mx")
//
// 좌표계: 원점 = 케이스 중심, Z=0 = 출력 베드.

part = "both";    // "bottom" | "plate" | "both" | "test_hole" | "test_boss"
switch = "mx";    // "mx" | "choc"
flip_axis = "y";  // 출력한 상판을 뒤집는 방향: "y" = 좌우로(책장 넘기듯), "x" = 위아래로. 구멍 위치가 이 값에 맞춰 반전됨

/* ---------- 프린터 / 공정 ---------- */
nozzle = 0.4;
layer  = 0.2;
tol    = 0.2;   // 끼워맞춤 공차 (한 면당). 프린터마다 시험 출력으로 조정
$fn    = 48;

/* ---------- 키 배열 (가정: 2행 x 3열) ---------- */
cols  = 3;
rows  = 2;
keycap  = 18.0;   // 키캡 크기 (정사각, 사용자 제공)
key_gap = 1.0;    // 인접 키캡 사이 최소 간격 (닿아서 걸리지 않게)

// 스위치별 치수 [키 간격 X, 키 간격 Y, 홀 X, 홀 Y, 플레이트 두께, 내부 높이]
//   mx   : 간격 19.05 x 19.05, 홀 14.0 x 14.0, 플레이트 1.5, 내부 11
//   choc : 간격 = 키캡 + key_gap = 19 x 19 (키캡 18x18이면 17~18mm 간격은 키캡이 겹침),
//          홀 14.0 x 15.0 (사용자 제공), 플레이트 1.2, 내부 9
sw = (switch == "choc") ? [keycap + key_gap, keycap + key_gap, 14.0, 15.0, 1.2, 9.0]
                        : [19.05, 19.05, 14.0, 14.0, 1.5, 11.0];
pitch_x = sw[0];
pitch_y = sw[1];
hole_x  = sw[2] + tol/2;   // 스위치 홀 가로 (공칭 + 보정 0.1). 시험 출력으로 확정
hole_y  = sw[3] + tol/2;   // 스위치 홀 세로

/* ---------- 케이스 ---------- */
wall     = 2.0;   // 노즐 폭의 정수배(5배)
floor_t  = 1.6;   // 바닥 두께 (레이어 높이의 배수)

/* ---------- 스위치 래치 홈 (상판 안쪽) ----------
   스위치가 빠지는 원인은 상판이 래치 간격보다 두껍거나 홀이 커서 래치가 상판 아랫면에 못 걸리는 것.
   홀 둘레의 아랫면에 홈(포켓)을 파서, 윗면~홈 천장 두께를 latch_t(래치 간격)로 고정한다.
   래치는 홈 안으로 벌어져 천장 가장자리에 걸린다. 상판 전체 두께는 홈 깊이만큼 늘어 강성도 오른다.
   출력 방향(윗면이 베드)에서 홈은 위로 열린 구멍이라 오버행/서포트가 없다. */
groove_on  = true;   // false면 홈 없이 예전 형상
latch_t    = sw[4];  // 윗면~홈 천장 두께 = 래치가 물리는 두께 (MX 1.5 / Choc 1.2)
groove_h   = 1.0;    // 홈 깊이 (상판 아랫면에서 위로). 래치 높이보다 커야 함
groove_out = 0.8;    // 홀 가장자리에서 바깥으로 넓히는 폭 (한 면당). 래치 돌출량보다 커야 함
groove_r   = 1.0;    // 홈 모서리 반경
plate_t  = latch_t + (groove_on ? groove_h : 0);  // 상판 전체 두께
margin   = 8;     // 키 격자 바깥 여유 (외곽 기준)
inner_h  = sw[5];  // 플레이트 아래 내부 높이 (스위치 하부 + 배선 + MCU 커넥터 여유)
corner_r = 3;     // 외곽 모서리 반경
chamfer  = 0.6;   // 바닥 가장자리 챔퍼 (엘리펀트풋 완화)

/* ---------- 나사 (M3 삽입너트) ---------- */
boss_d    = 6.4;
insert_d  = 4.0;    // M3 열압입 너트용 구멍 (수직 구멍)
insert_h  = 5.0;
screw_clr = 3.4;    // 플레이트 관통 구멍
boss_off  = 2.0;    // 내부 벽면에서 보스 중심까지 거리. 벽에 겹쳐 슬릿을 막고, 안쪽 모서리 호(반경 1)가
                    // 보스 원 안에 완전히 들어가야 함: sqrt(2)*(boss_off-1)+1 < boss_d/2 (0.06mm 틈 방지)

/* ---------- MCU 구역 (Iskra 참조: Pro Micro / nice!nano 폼팩터를 키 격자 옆에 평평하게 배치) ---------- */
mcu_l     = 33.0;   // 보드 길이 (Y 방향, USB가 뒷벽 쪽)
mcu_w     = 18.0;   // 보드 폭 (X 방향)
mcu_t     = 1.2;    // 보드 PCB 두께
mcu_clr   = 0.5;    // 보드 둘레 여유 (한 면당)
mcu_gap   = 1.5;    // 마지막 키 홀과 MCU 구역 사이 간격

/* ---------- MCU 고정 ----------
   위치 고정: 하부 케이스에 포켓 벽(왼쪽, 앞쪽). 보드는 위에서 곧게 내려놓는다.
   들뜸 방지: 상판 아래로 뻗은 기둥 4개가 보드 상면 위 mcu_hold_gap 간격에서 멈춘다 (눌러서 부품에 힘이 걸리지 않음).
   기둥 위치(mcu_hold_dx/dy)는 쓰는 보드의 부품 배치에 맞게 조정. */
mcu_wall      = 1.2;   // 포켓 벽 두께 (노즐 0.4의 3배)
mcu_wall_over = 1.0;   // 포켓 벽이 보드 상면보다 높은 만큼
mcu_hold_d    = 3.0;   // 눌림 기둥 지름
mcu_hold_gap  = 0.3;   // 기둥 끝과 보드 상면 사이 간격
mcu_hold_dx   = 7.5;   // 기둥 X 위치 (보드 중심 기준 +-)
mcu_hold_dy   = 9.0;   // 기둥 Y 위치 (보드 중심 기준 +-)
mcu_lift  = 2.0;    // 보드 하면 높이 (핀/납땜 여유, 받침대 높이)

/* ---------- 바닥 바깥면 글자 (음각) ----------
   베드에 닿는 면에 새기므로 서포트가 필요 없다. 케이스를 책장 넘기듯(좌우로) 뒤집어 바닥을 보면
   글자가 정방향으로 읽히고, 글자의 위쪽이 USB가 있는 뒷벽(+Y)을 향한다. */
label_on    = true;
label_text  = "SHORTKEY";
label_font  = "Liberation Sans:style=Bold";
label_w     = 60;     // 글자 전체 가로 폭 (mm). 높이는 비율대로
label_depth = 0.6;    // 새김 깊이 (3레이어). 바닥 두께 floor_t(1.6)에서 남는 두께는 1.0
label_space = 1.15;   // 글자 간격 (1 = 기본)

/* ---------- USB-C 개구부 (뒷벽) ----------
   플러그 금속부(약 9x3.3)가 아니라 케이블 몰드(손잡이)가 벽을 통과해 커넥터 면까지 닿아야 한다.
   그래서 개구부는 몰드 크기 + 여유로 잡는다. 몰드가 더 크면 mold_w/mold_h만 키울 것.
   개구부는 벽 윗면까지 열린 홈이고, 상판이 위를 덮는다 (천장 브릿지/오버행 없음). */
mold_w  = 12.5;                   // 케이블 몰드 가로 (일반 USB-C 케이블 10~14mm). 실제 케이블을 재서 조정
mold_h  = 7.0;                    // 케이블 몰드 세로 (보통 5.5~8mm)
usb_clr = 1.0;                    // 몰드 둘레 여유 (한 면당)
usb_w   = mold_w + 2*usb_clr;
usb_h   = mold_h + 2*usb_clr;
usb_conn_h = 3.2;                 // 커넥터 높이 (PCB 위)
usb_zc  = mcu_lift + mcu_t + usb_conn_h/2;   // 커넥터 중심 높이 (바닥 floor_t 위)
usb_z   = max(0.4, usb_zc - usb_h/2);        // 홈 하단 높이. 바닥면 근처까지 내려감

/* ---------- 파생 치수 ---------- */
grid_w  = cols * pitch_x;
grid_d  = rows * pitch_y;
// MCU 구역을 위해 오른쪽으로 늘리는 폭: 마지막 키 홀 오른쪽 끝 + mcu_gap 뒤에 보드 구역이 시작하도록 계산
mcu_extra = mcu_gap + (mcu_w + 2*mcu_clr) + wall + hole_x/2 - pitch_x/2 - margin;
out_w   = grid_w + 2*margin + mcu_extra;
out_d   = grid_d + 2*margin;
grid_cx = -mcu_extra/2;           // 키 격자 중심 X (MCU 구역만큼 왼쪽으로 이동)
body_h  = floor_t + inner_h;      // 하부 케이스 높이
in_w    = out_w - 2*wall;
in_d    = out_d - 2*wall;
mcu_cx  = in_w/2 - mcu_clr - mcu_w/2;              // MCU 구역 중심 (오른쪽 벽에 붙임)
mcu_cy  = in_d/2 - mcu_clr - mcu_l/2;              // USB 끝이 뒷벽에 닿도록
usb_x   = mcu_cx;

// 바닥 바깥면 음각 글자. 아래에서 봤을 때 정방향이 되도록 X 반전
module label_cut() {
    if (label_on)
        translate([0, 0, -0.1])
            linear_extrude(label_depth + 0.1)
                mirror([1, 0, 0])
                    resize([label_w, 0], auto = true)
                        text(label_text, size = 10, font = label_font, spacing = label_space,
                             halign = "center", valign = "center");
}

// 둥근 사각형 (2D)
module rrect(w, d, r) {
    offset(r) square([w - 2*r, d - 2*r], center=true);
}

// 바닥 챔퍼가 있는 외곽 솔리드
module outer_solid(h) {
    hull() {
        linear_extrude(0.01) rrect(out_w - 2*chamfer, out_d - 2*chamfer, corner_r - chamfer);
        translate([0, 0, chamfer]) linear_extrude(h - chamfer) rrect(out_w, out_d, corner_r);
    }
}

// 뒤쪽 오른쪽 모서리 보스는 MCU(USB 끝)와 겹쳐서 제외 -> 보스 3개
function boss_pos() = [
    for (sx = [-1, 1], sy = [-1, 1])
        if (!(sx == 1 && sy == 1))
            [sx * (in_w/2 - boss_off), sy * (in_d/2 - boss_off)]
];

// 확인용 MCU 자리 표시 (출력물 아님)
module mcu_ghost() {
    color("green", 0.5)
        translate([mcu_cx - mcu_w/2, mcu_cy - mcu_l/2, floor_t + mcu_lift])
            cube([mcu_w, mcu_l, mcu_t]);
}

module bottom() {
    difference() {
        union() {
            difference() {
                outer_solid(body_h);
                // 내부 공간
                translate([0, 0, floor_t])
                    linear_extrude(inner_h + 1) rrect(in_w, in_d, max(corner_r - wall, 0.5));
            }
            // MCU 받침 리브: 핀이 있는 양쪽 가장자리(3mm)는 피하고 가운데만 받침
            for (dy = [-8, 8])
                translate([mcu_cx - (mcu_w - 6)/2, mcu_cy + dy - 1.5, floor_t - 0.01])
                    cube([mcu_w - 6, 3, mcu_lift + 0.01]);
            // MCU 포켓 벽: 왼쪽(키 쪽)과 앞쪽. 오른쪽/뒤쪽은 케이스 벽이 막음. 위에서 곧게 내려놓는 구조
            translate([mcu_cx - mcu_w/2 - mcu_clr - mcu_wall, mcu_cy - mcu_l/2 - mcu_clr - mcu_wall, floor_t - 0.01])
                cube([mcu_wall, mcu_l + 2*mcu_clr + mcu_wall, mcu_lift + mcu_t + mcu_wall_over + 0.01]);
            translate([mcu_cx - mcu_w/2 - mcu_clr - mcu_wall, mcu_cy - mcu_l/2 - mcu_clr - mcu_wall, floor_t - 0.01])
                cube([mcu_w + 2*mcu_clr + mcu_wall, mcu_wall, mcu_lift + mcu_t + mcu_wall_over + 0.01]);
            // 나사 보스 (상단이 벽과 같은 높이 -> 플레이트가 얹힘)
            for (p = boss_pos())
                translate([p[0], p[1], floor_t - 0.01]) cylinder(d=boss_d, h=inner_h + 0.01);
        }
        // 삽입너트 구멍
        for (p = boss_pos())
            translate([p[0], p[1], body_h - insert_h]) cylinder(d=insert_d, h=insert_h + 0.1);
        // 바닥 바깥면 글자 (음각)
        label_cut();
        // USB-C 개구부 (뒷벽 +Y)
        // 몰드 크기의 홈. 벽 윗면까지 열려 있어 서포트 없이 출력된다 (상판이 덮음)
        translate([usb_x - usb_w/2, out_d/2 - wall - 0.5, floor_t + usb_z])
            cube([usb_w, wall + 1, body_h - floor_t - usb_z + 1]);
    }
}

// 스위치 홀 아랫면 래치 홈 (z = latch_t ~ plate_t, 아랫면 쪽으로 열림)
module latch_groove() {
    if (groove_on)
        translate([0, 0, latch_t])
            linear_extrude(groove_h + 0.1)
                rrect(hole_x + 2*groove_out, hole_y + 2*groove_out, groove_r);
}

// 상판 (조립 방향의 XY 좌표). 보스/MCU 배치가 좌우·앞뒤 비대칭이라, 모든 구멍·기둥 좌표는
// 이 모듈에서 케이스(bottom)와 같은 XY로 잡는다. 출력용 plate()는 이것을 뒤집은 거울상이다.
// z=0이 윗면(보이는 면), z=plate_t가 아랫면(MCU 기둥이 이쪽으로 뻗음).
module plate_asm() {
    hold_len = inner_h - mcu_lift - mcu_t - mcu_hold_gap;
    difference() {
        union() {
            linear_extrude(plate_t) rrect(out_w, out_d, corner_r);
            for (sx = [-1, 1], sy = [-1, 1])
                translate([mcu_cx + sx*mcu_hold_dx, mcu_cy + sy*mcu_hold_dy, plate_t - 0.01])
                    cylinder(d=mcu_hold_d, h=hold_len + 0.01);
        }
        for (c = [0 : cols-1], r = [0 : rows-1])
            translate([grid_cx + (c - (cols-1)/2) * pitch_x, (r - (rows-1)/2) * pitch_y, 0]) {
                translate([0, 0, plate_t/2]) cube([hole_x, hole_y, plate_t + 0.2], center=true);
                latch_groove();
            }
        for (p = boss_pos())
            translate([p[0], p[1], -0.1]) cylinder(d=screw_clr, h=plate_t + 0.2);
    }
}

// 출력용 상판: 윗면이 베드에 닿는다. 출력한 상판을 flip_axis 방향으로 뒤집어 케이스에 얹으면
// 구멍이 케이스 보스와 맞도록 plate_asm()을 그 축으로 거울 반전한다.
//   "y" : Y축을 중심으로 뒤집기 = 책장 넘기듯 좌우로 뒤집기 (X 반전) [기본]
//   "x" : X축을 중심으로 뒤집기 = 위아래로 뒤집기 (Y 반전)
module plate() {
    if (flip_axis == "x") mirror([0, 1, 0]) plate_asm();
    else mirror([1, 0, 0]) plate_asm();
}

// 조립 상태 확인용: 출력한 plate()를 flip_axis로 뒤집어 케이스 위에 얹은 모습 (= plate_asm을 z 반전)
module plate_assembled(z0) {
    translate([0, 0, z0 + plate_t]) mirror([0, 0, 1]) plate_asm();
}

// ---------- 시험 출력 조각 (공차 확인용, 케이스 출력 전에 먼저 출력) ----------
// 스위치 홀 1개: 실제 플레이트와 같은 두께/홀 치수. 스위치를 끼워 헐거움/빡빡함 확인 -> tol 조정
module test_hole() {
    difference() {
        linear_extrude(plate_t) rrect(hole_x + 10, hole_y + 10, 2);
        translate([0, 0, -0.1]) linear_extrude(plate_t + 0.2) square([hole_x, hole_y], center=true);
        latch_groove();
    }
}

// 나사 보스 1개: 실제와 같은 보스 지름/삽입너트 구멍 지름과 깊이. 삽입너트 압입 확인
module test_boss() {
    difference() {
        union() {
            linear_extrude(floor_t) rrect(14, 14, 2);
            cylinder(d=boss_d, h=floor_t + insert_h + 3);
        }
        translate([0, 0, floor_t + 3]) cylinder(d=insert_d, h=insert_h + 0.1);
    }
}

if (part == "test_hole") test_hole();
else if (part == "test_boss") test_boss();
else if (part == "bottom") bottom();
else if (part == "plate") plate();
else {
    bottom();
    mcu_ghost();
    plate_assembled(body_h + 8);
}
