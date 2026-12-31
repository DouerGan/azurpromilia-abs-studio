-- UI strings only. Never translate profile IDs, preset keys or user filenames.
local L={codes={'zh','ja','ko','en'},names={'简体中文','日本語','한국어','English'},index=1}
L.fonts={{'Microsoft YaHei','SimHei'},{'Yu Gothic UI','Meiryo','MS Gothic'},{'Malgun Gothic','Gulim','Dotum'},{'Segoe UI','Arial'}}
-- Each row uses the current panel font. Keep English names available for recovery.
L.options={
 {'简体中文','日语   /   Japanese','韩语   /   Korean','英语   /   English'},
 {'中国語（簡体字） / Chinese','日本語','韓国語   /   Korean','英語   /   English'},
 {'중국어 간체   /   Chinese','일본어   /   Japanese','한국어','영어   /   English'},
 {'Simplified Chinese','Japanese','Korean','English'}
}
local dict={}
local function add(zh,ja,ko,en) dict[zh]={zh,ja,ko,en} end
function L.set(code)
 L.index=1
 for i,v in ipairs(L.codes) do if v==code then L.index=i;break end end
end
function L.t(s,...)
 local row=dict[s];local text=row and row[L.index] or s
 if select('#',...)>0 then return string.format(text,...) end
 return text
end
add('语言','言語','언어','Language')
add('界面语言','表示言語','표시 언어','Display language')
add('当前语言：%s','使用中：%s','현재 언어: %s','Current: %s')
add('方向键选择 · %s 应用','方向キーで選択 · %s で適用','방향키로 선택 · %s 적용','Arrow keys to select  ·  %s to apply')
add('%s / %s 切页，离开本页取消选择','%s / %s で移動すると選択を破棄','%s / %s 페이지 이동 시 선택 취소','%s / %s to leave without applying')
add('语言已保存','言語を保存しました','언어를 저장했습니다','Language saved')
add('仅本次生效，语言设置未能保存','今回のみ適用。設定を保存できません','이번에만 적용됩니다. 저장 실패','Applied for this session only. Save failed.')
add('身形工作台','体型エディタ','체형 편집기','Body Studio')
add('上臂','上腕','위팔','Upper arm')
add('前臂','前腕','아래팔','Forearm')
add('头部与颈部','頭部と首','머리와 목','Head & neck')
add('头部颈部','頭部と首','머리와 목','Head & neck')
add('头部','頭部','머리','Head')
add('双耳与颈部','両耳と首','양쪽 귀와 목','Ears & neck')
add('角色','キャラ','캐릭터','Hero')
add('胸部整体','バスト','가슴 전체','Bust')
add('胸部细节','バスト詳細','가슴 세부','Details')
add('腰腹与下背','ウエスト','허리와 등','Waist')
add('腰腹下背','ウエスト','허리와 등','Waist')
add('胸廓与肩部','胸郭と肩','흉곽과 어깨','Torso')
add('胸廓肩部','胸郭と肩','흉곽과 어깨','Torso')
add('骨盆与臀部','骨盤とヒップ','골반과 엉덩이','Pelvis')
add('骨盆臀部','骨盤とヒップ','골반과 둔부','Pelvis')
add('大腿','太もも','허벅지','Thighs')
add('小腿','すね','종아리','Calves')
add('基础尺寸','基本サイズ','기본 크기','Size')
add('形状联动','形状の連動','형태 연동','Shape')
add('内侧','内側','안쪽','Inner')
add('外侧','外側','바깥쪽','Outer')
add('腰部','腰','허리','Waist')
add('下背与比例','腰背と比率','등과 비율','Lower back')
add('胸廓','胸郭','흉곽','Rib cage')
add('肩部','肩','어깨','Shoulders')
add('骨盆','骨盤','골반','Pelvis')
add('臀部与髋部','ヒップと腰幅','둔부와 고관절','Glutes & hips')
add('整体尺寸','全体サイズ','전체 크기','Overall')
add('局部细节','細部','세부 조정','Details')
add('裙摆','裾','치맛단','Skirt')
add('外扩','広げる','벌리기','Flare')
add('抬起','持ち上げ','올리기','Lift')
add('联调','全体','전체','All')
add('左','左','왼쪽','L');add('中','中央','중앙','C');add('右','右','오른쪽','R')
add('裙摆组','グループ','그룹','Group')
add('读取中','読込中','읽는 중','Loading')
add('已匹配','対応','지원','OK');add('未匹配','非対応','미지원','N/A')
add('仅抬起','上のみ','올림만','Lift');add('仅外扩','外のみ','벌림만','Flare')
add('未匹配到裙摆骨骼','裾のボーンなし','치맛단 본 없음','No skirt bones')
add('已匹配 %d/8 组','対応：%d/8 組','지원 그룹: %d/8','%d/8 groups found')
add('当前 %s','選択 %s','선택 %s','Group %s')
add('联调 + 分调 · 外扩、抬起分别限幅 · 退格归零当前项','全体と個別を加算 · Backspace で項目をリセット','전체와 개별 합산 · Backspace로 현재 항목 초기화','Offsets add to All. Backspace resets this row.')
add('正值向外，负值向内；分调叠加在联调上','＋で外、−で内。個別値は全体値に加算','+ 바깥쪽, − 안쪽. 개별 값은 전체 값에 더해집니다','+ out, − in. Side offsets add to All.')
add('正值抬起，负值下移；分调叠加在联调上','＋で上、−で下。個別値は全体値に加算','+ 위, − 아래. 개별 값은 전체 값에 더해집니다','+ up, − down. Side offsets add to All.')
add('零点为原形，左右对称调整','0 は元の形状。左右対称に調整','0은 원래 체형입니다. 좌우 대칭으로 조절합니다','Zero restores the original shape on both sides.')
add('局部缩放，不移动关节','関節を動かさず局所的に拡縮','관절을 움직이지 않고 크기만 조절합니다','Local scaling only. Joints stay in place.')
add('增加高度和厚度，略收宽度','高さと厚みを増し、幅を少し狭めます','높이와 두께를 늘리고 폭을 약간 줄입니다','Adds height and depth, slightly narrows width.')
add('以厚度为主，联动高度与内侧','厚みを中心に高さと内側も調整','두께를 중심으로 높이와 안쪽도 조절합니다','Mainly depth, plus height and inner volume.')
add('减小厚度，略增宽度','厚みを減らし、幅を少し広げます','두께를 줄이고 폭을 약간 늘립니다','Reduces depth and slightly increases width.')
add('正值偏内侧，负值偏外侧','＋で内側、−で外側に寄せます','+ 안쪽, − 바깥쪽으로 조절합니다','Positive favors inner, negative favors outer.')
add('正值收紧腰背，略增胸廓和骨盆宽度','＋で腰を絞り、胸郭と骨盤を少し広げます','+ 허리를 조이고 흉곽과 골반을 조금 넓힙니다','Narrows waist, widens ribs and pelvis slightly.')
add('通过腿根后侧和髋部外侧联动','太もも付け根の後ろと腰の外側を連動','허벅지 위쪽 뒤와 골반 바깥쪽을 함께 조절','Links the upper rear thighs and outer hips.')
add('侧重腿根后侧厚度及高度','太もも付け根の後ろの厚みと高さを調整','허벅지 위쪽 뒤의 두께와 높이를 조절','Adjusts upper rear thigh depth and height.')
add('沿用原第 81 项的骨盆和髋部联动','旧項目 81 の骨盤と腰の連動を維持','기존 81번의 골반 및 고관절 연동 유지','Links pelvis and hips as in legacy slot 81.')
add('仅匹配主体辅助骨，影响范围因模型而异','補助ボーンのみ。効果はモデルによります','보조 본만 적용되며 모델마다 범위가 다릅니다','Helper bones only. Coverage varies by model.')
add('仅匹配扭转辅助骨，不改变关节旋转','ねじり補助ボーンのみ。関節の回転は維持','비틀림 보조 본만 적용하며 관절 회전은 유지','Twist helpers only. Joint rotation is unchanged.')
add('未匹配：当前服装不支持此项','この衣装では使用できません','현재 의상에서 지원하지 않는 항목입니다','Not supported by the current outfit.')
add('大幅调节，注意衣物接缝与拉伸','大幅な調整です。服の縫い目や伸びに注意','조절 폭이 큽니다. 옷의 이음새와 늘어짐에 주의','Large change. Check seams and stretching.')
add('鼠标 / 键盘','マウス・キー','마우스 / 키','Mouse + keys');add('键盘模式','キー操作','키보드','Keyboard')
add('%s/%s 翻页 · ↑↓ 选择 · ←→ 调整 · 右Shift 加速','%s/%s ページ · ↑↓ 選択 · ←→ 調整 · 右Shift 加速','%s/%s 페이지 · ↑↓ 선택 · ←→ 조절 · 우Shift 가속','%s/%s Page   ↑↓ Row   ←→ Edit   RShift ×10')
add('↑↓ 选择 · ←→ 调整 · %s 换组 · 右 Shift 加速','↑↓ 選択 · ←→ 調整 · %s 組切替 · 右Shift 加速','↑↓ 선택 · ←→ 조절 · %s 그룹 · 우Shift 가속','↑↓ Row   ←→ Edit   %s Group   RShift ×10')
add('按角色自动保存','キャラ別に自動保存','캐릭터별 자동 저장','Autosave per hero');add('已保存','保存済み','저장됨','Saved')
add('保存中…','保存中…','저장 중…','Saving…');add('只读 · 存档异常','読込専用 · 異常','읽기 전용 · 오류','Read only')
add('写入失败 · 重试中','保存失敗 · 再試行中','저장 실패 · 재시도 중','Retrying save')
add('存档异常 · 只读','セーブ異常 · 読込専用','저장 오류 · 읽기 전용','Save error · read only')
add('ABS 已加载 · 等待角色','ABS 読込済み · キャラ待機中','ABS 로드 완료 · 캐릭터 대기','ABS loaded · waiting for hero')
add('身材脚本载入失败:','スクリプト読込失敗: ','스크립트 로드 실패: ','Script load failed: ')
add('存档读取异常，已禁止写入','セーブ読込失敗。書込を停止しました','저장 파일 읽기 오류로 쓰기 중지','Save unreadable. Writes disabled.')
add('等待绑定','接続待ち','연결 대기','Waiting for model');add('独立预览','単独プレビュー','독립 미리보기','Standalone preview')
add('同步预览','同期プレビュー','동기 미리보기','Synced preview');add('查找预览','プレビュー検索中','미리보기 검색 중','Finding preview')
add('编辑中','編集中','편집 중','Editing');add('已就绪','準備完了','준비 완료','Ready')
add('预设管理','プリセット','프리셋','Presets');add('← 身形编辑','← 体型編集','← 체형 편집','← Editor')
add('身形预设 / 插槽','体型プリセット','체형 프리셋','Body presets')
add('目录：','保存先：','폴더: ','Folder: ');add('每个 .abson 文件就是一个身形插槽','各 .abson ファイルが 1 件のプリセットです','.abson 파일 하나가 프리셋 하나입니다','One preset per .abson file')
add('↑↓选择预设 · ←→选择操作 · %s确认','↑↓ プリセット · ←→ 操作 · %s 決定','↑↓ 프리셋 · ←→ 작업 · %s 확인','↑↓ Preset   ←→ Action   %s Confirm')
add('预设 %d / %d','プリセット %d / %d','프리셋 %d / %d','Preset %d / %d')
add('暂无预设 · 请选择新建','プリセットなし · 新規で作成','프리셋 없음 · 새로 만들기 선택','No presets. Choose New to create one.')
add('应用','適用','적용','Apply');add('覆盖','上書き','덮기','Save');add('新建','新規','신규','New');add('全0','ゼロ','초기화','Zero')
add('删除','削除','삭제','Del');add('刷新','更新','갱신','Reload');add('打开目录','フォルダを開く','폴더 열기','Open folder')
add('已新建全0预设：','ゼロで作成：','기본값 생성: ','New zero preset: ');add('已新建：','作成：','생성: ','Created: ')
add('新建失败：未写入文件','作成に失敗しました','만들지 못했습니다','Could not create file.')
add('请先选择 .abson 文件','.abson を選択してください','.abson 파일을 선택하세요','Select an .abson file first.')
add('读取失败：文件未删除','読込失敗。ファイルは保持されます','읽기 실패. 파일은 삭제되지 않았습니다','Read failed. File retained.')
add('文件可读但没有有效身形参数','有効な体型データがありません','유효한 체형 값이 없습니다','No valid body settings in this file.')
add('已应用：%s（%d 项）','適用：%s（%d 項目）','적용: %s (%d개)','Applied: %s (%d values)')
add('没有选中的预设，请先新建','先にプリセットを作成してください','먼저 프리셋을 만드세요','Create a preset first.')
add('已覆盖：','上書き：','덮어씀: ','Saved: ');add('写入失败，原文件未改动','保存失敗。元のファイルは変更なし','저장 실패. 원본이 유지됩니다','Save failed. Original unchanged.')
add('没有选中的预设','未選択です','선택된 프리셋 없음','No preset selected.')
add('已删除：','削除：','삭제: ','Deleted: ');add('删除失败：原文件未改动','削除失敗。元のファイルは変更なし','삭제 실패. 원본이 유지됩니다','Delete failed. Original unchanged.')
add('请先选择预设','プリセットを選択してください','프리셋을 먼저 선택하세요','Select a preset first.')
add('再次确认应用「%s」，未保存的调整会丢失。','「%s」を適用しますか？未保存の調整は失われます。再度決定で適用。','%s 적용 시 저장하지 않은 조정이 사라집니다. 다시 확인하세요.','Apply %s? Unsaved changes will be lost. Confirm again.')
add('再次确认覆盖「%s」。','「%s」を上書きしますか？再度決定で実行。','%s 덮어쓰기: 다시 확인하세요.','Overwrite %s? Confirm again.')
add('再次确认删除「%s」。','「%s」を削除しますか？再度決定で実行。','%s 삭제: 다시 확인하세요.','Delete %s? Confirm again.')
add('已刷新预设列表','一覧を更新しました','목록을 갱신했습니다','Preset list refreshed.')
add('已请求打开预设目录','フォルダを開きます','폴더 열기를 요청했습니다','Requested folder open.')
add('打开目录失败，请手动访问存储目录','開けません。保存先を確認してください','폴더를 직접 열어 주세요','Cannot open folder. Use the path above.')
-- The navigation list hides legacy controls, but slot numbers remain stable.
local names={
 [1]={'バストサイズ','가슴 크기','Bust size'},[2]={'バストの長さ','가슴 길이','Length'},[3]={'バストの厚み','가슴 두께','Depth'},[4]={'バストの幅','가슴 너비','Width'},
 [5]={'外側サイズ','바깥 크기','Outer size'},[6]={'内側サイズ','안쪽 크기','Inner size'},[7]={'内側の長さ','안쪽 길이','Inner length'},[8]={'内側の幅','안쪽 너비','Inner width'},
 [9]={'外側の長さ','바깥 길이','Outer length'},[10]={'外側の幅','바깥 너비','Outer width'},[11]={'腰背の長さ','등 길이','Back length'},[12]={'腰背の幅','등 너비','Back width'},
 [13]={'腰背の厚み','등 두께','Back depth'},[14]={'腰の高さ','허리 높이','Waist height'},[15]={'腰の幅','허리 너비','Waist width'},[16]={'胸郭の長さ','흉곽 길이','Rib length'},
 [17]={'胸郭の幅','흉곽 너비','Rib width'},[18]={'胸郭の厚み','흉곽 두께','Rib depth'},[19]={'肩幅','어깨 너비','Width'},[20]={'肩の高さ','어깨 높이','Height'},
 [21]={'骨盤の高さ','골반 높이','Height'},[22]={'骨盤の幅','골반 너비','Width'},[23]={'骨盤の厚み','골반 두께','Depth'},[24]={'腰外側の高さ','골반 옆 높이','Hip height'},
 [25]={'ヒップの幅','엉덩이 너비','Glute width'},[26]={'太ももの太さ','허벅지 굵기','Thickness'},[27]={'太ももの長さ','허벅지 길이','Length'},[28]={'太ももの幅','허벅지 너비','Width'},
 [29]={'太ももの厚み','허벅지 두께','Depth'},[30]={'脚の付け根幅','사타구니 폭','Groin width'},[31]={'すねの長さ','종아리 길이','Length'},[32]={'すねの幅','종아리 너비','Width'},
 [33]={'すねの厚み','종아리 두께','Depth'},[34]={'膝の幅','무릎 너비','Knee width'},[35]={'足首の幅','발목 너비','Ankle width'},
 [65]={'肩の厚み','어깨 두께','Depth'},[66]={'丸み','둥근 정도','Roundness'},[67]={'ボリューム','볼륨','Fullness'},[68]={'平らさ','납작함','Flatness'},
 [69]={'内外の比率','안팎 비율','In/out ratio'},[70]={'内側の厚み','안쪽 두께','Inner depth'},[71]={'外側の厚み','바깥 두께','Outer depth'},
 [72]={'腰全体','허리 전체','Waist size'},[73]={'腰背全体','등 전체','Back size'},[74]={'腰の厚み','허리 두께','Waist depth'},[75]={'くびれ','허리 굴곡','Taper'},
 [76]={'胸郭全体','흉곽 전체','Rib size'},[77]={'肩全体','어깨 전체','Size'},[78]={'骨盤全体','골반 전체','Size'},[79]={'ヒップ全体','엉덩이 전체','Glute size'},
 [80]={'ヒップの丸み','둔부 곡선','Roundness'},[81]={'股の高さ','가랑이 높이','Crotch height'},[82]={'腰外側の厚み','골반 옆 두께','Hip depth'},[83]={'腰外側の幅','골반 옆 너비','Hip width'},
 [84]={'ヒップの長さ','엉덩이 길이','Glute length'},[85]={'ヒップの厚み','엉덩이 두께','Glute depth'},[86]={'太もも中央','허벅지 중심','Main girth'},[87]={'ねじり部太さ','비틀림 굵기','Twist girth'},
 [88]={'付け根の長さ','사타구니 길이','Groin length'},[89]={'付け根の厚み','사타구니 두께','Groin depth'},[90]={'すねの太さ','종아리 굵기','Thickness'},[91]={'すね中央','종아리 중심','Main girth'},
 [92]={'ねじり部太さ','비틀림 굵기','Twist girth'},[93]={'膝の長さ','무릎 길이','Knee length'},[94]={'膝の厚み','무릎 두께','Knee depth'},[95]={'足首の長さ','발목 길이','Ankle length'},[96]={'足首の厚み','발목 두께','Ankle depth'},
 [36]={'上腕全体の太さ','위팔 전체 굵기','Upper arm girth'},[37]={'上腕の長さ','위팔 길이','Upper arm length'},[38]={'上腕の幅','위팔 너비','Upper arm width'},[39]={'肩側の幅','어깨 쪽 너비','Shoulder-side width'},[40]={'肘の幅','팔꿈치 너비','Elbow width'},
 [41]={'前腕全体の太さ','아래팔 전체 굵기','Forearm girth'},[42]={'前腕の長さ','아래팔 길이','Forearm length'},[43]={'前腕の幅','아래팔 너비','Forearm width'},[44]={'肘の幅','팔꿈치 너비','Elbow width'},[45]={'手首の幅','손목 너비','Wrist width'},
 [56]={'頭部サイズ','머리 크기','Head size'},[57]={'頭部の長さ','머리 길이','Head length'},[58]={'頭部の厚み','머리 두께','Head depth'},[59]={'頭部の幅','머리 너비','Head width'},[60]={'両耳のサイズ','양쪽 귀 크기','Ear size'},[61]={'首の太さ','목 굵기','Neck girth'},[62]={'首の長さ','목 길이','Neck length'},[63]={'首の幅','목 너비','Neck width'},[64]={'首の厚み','목 두께','Neck depth'},
 [97]={'上腕の厚み','위팔 두께','Upper arm depth'},[98]={'上腕メインの太さ','위팔 본체 굵기','Upper arm main girth'},[99]={'ねじり部の太さ','비틀림 부위 굵기','Twist girth'},[100]={'肩側の長さ','어깨 쪽 길이','Shoulder-side length'},[101]={'肘の長さ','팔꿈치 길이','Elbow length'},
 [102]={'前腕の厚み','아래팔 두께','Forearm depth'},[103]={'前腕メインの太さ','아래팔 본체 굵기','Forearm main girth'},[104]={'ねじり部の太さ','비틀림 부위 굵기','Twist girth'},[105]={'肘の長さ','팔꿈치 길이','Elbow length'},[106]={'手首の長さ','손목 길이','Wrist length'},
 [118]={'両耳の長さ','양쪽 귀 길이','Ear length'},[119]={'両耳の厚み','양쪽 귀 두께','Ear depth'},[120]={'両耳の幅','양쪽 귀 너비','Ear width'},}
function L.row(id,original)
 if L.index==1 then return original end
 return names[id] and names[id][L.index-1] or L.t(original)
end
return L
