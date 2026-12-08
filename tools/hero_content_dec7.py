#!/usr/bin/env python3
"""Voice lines, interactive tap dialogues, Bond Memories, and Profiles for the 7 December 2026 update:
- 21 New Heroes (each with distinct personality, 8 voiced categories + multi-line interactive click dialogues,
  3 Bond Memory episodes, and complete Profile)
- 17 New Enemies (personality lines in voice_lines.json)
Merges cleanly into data/voice_lines.json, data/memories.json, data/profiles.json, and data/hero_tap_dialogs.json.
"""
import json
import os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
C = "commander"


def V(pitch, rate, greet, tap, bond, skill, win, summon, hurt, ko):
    return {
        "pitch": pitch,
        "rate": rate,
        "lines": {
            "greet": greet,
            "tap": tap,
            "bond": bond,
            "skill": skill,
            "win": win,
            "summon": summon,
            "hurt": hurt,
            "ko": ko,
        },
    }


def ep(title, *lines):
    return {"title": title, "lines": [list(x) for x in lines]}


# ---------------------------------------------------------------------------
# 21 NEW HEROES — Unique Anime JP + EN Voice Lines
# ---------------------------------------------------------------------------
HERO_VOICES = {
    "zara": V(
        1.10, 158,
        ["虚無の玉座から降りてきたわ、司令官。私の退屈を壊してみせて。", "I stepped down from the Void Throne, Commander. Shatter my boredom."],
        ["ふふ、虚無の女帝に気安く触れるなんて…いい度胸ね、もっと近くへ来なさい。", "Fufu, touching the Void Empress so casually... bold. Come closer."],
        ["星々が消えても、あなたの魂だけは私の宇宙に閉じ込めておくわ。", "Even when the stars fade, I will keep your soul safe inside my universe."],
        ["ヴォイド・シンギュラリティ、全てを呑み込め！", "Void Singularity — devour everything!"],
        ["虚無の前では、神話すら塵にすぎないわ。", "Before the Void, even myths are nothing but dust."],
        ["永劫の虚無女帝、ザラ。あなたの世界ごと、私のものにしてあげる。", "Zara, Void Empress of Eternity. Your world—and you—now belong to me."],
        ["くっ…面白いじゃない…！", "Tch... how amusing...!"],
        ["虚無は…決して滅びない…", "The Void... never truly fades..."],
    ),
    "bellona": V(
        1.08, 162,
        ["城塞の盾ベローナ、異常なし。あなたの背後は私が死守します。", "Bellona of the Iron Citadel reporting. Your back is guarded with my life."],
        ["ちょ、ちょっと司令官！鎧の隙間を突かないでください、くすぐったいです！", "H-hey, Commander! Don't poke between my armour plates, that tickles!"],
        ["この大盾を置くのは、あなたの隣にいる時だけと決めています。", "I only ever set this greatshield down when I am beside you."],
        ["アイアン・シタデル・ブルワーク！一歩も通さん！", "Iron Citadel Bulwark! Not a single step further!"],
        ["防衛完了。仲間は一人も倒させません。", "Defense complete. Not a single comrade falls on my watch."],
        ["鉄壁の守護者ベローナ・ブルワーク。我が盾に誓ってあなたを守り抜きます。", "Bellona Bulwark, Aegis of the Citadel. By my shield, I swear to protect you."],
        ["この程度、盾に傷すらつかぬ！", "This won't even scratch my shield!"],
        ["盾が…砕けるなんて…すまない…", "My shield... shattered... forgive me..."],
    ),
    "helia": V(
        1.14, 175,
        ["夜明けの太陽が昇ったわよ、司令官！今日も眩しく勝利しましょう！", "The dawn sun has risen, Commander! Let's shine brightly and win today!"],
        ["あっ、翼の羽根は熱いから気をつけて…って、もう慣れてるみたいね。", "Ah, careful, my solar feathers run warm... though it seems you're used to me."],
        ["太陽が毎日昇るのはね、あなたの笑顔を一番最初に照らしたいからよ。", "The reason the sun rises every morning is to light up your smile first."],
        ["ソーラー・ドーン・ジャッジメント！光よ燃え上がれ！", "Solar Dawn Judgement! Blaze forth, O light!"],
        ["暁の光の前に、闇は残らないわ！", "No shadow survives before the light of dawn!"],
        ["暁天の戦乙女ヘリア、推参！あなたの道を黄金の光で照らすわ！", "Helia, Solar Dawn Valkyrie, has arrived! I'll light your path in gold!"],
        ["きゃっ！まだ光は消えないわ！", "Kya! My light isn't out yet!"],
        ["太陽が…沈んでいく…", "The sun... is setting..."],
    ),
    "sirenna": V(
        1.12, 168,
        ["あら司令官、私の潮騒の歌に誘われて来たのかしら？ふふ、歓迎するわ♪", "Ara, Commander~ Did my tidal song lure you in? Fufu, welcome♪"],
        ["あんっ、鱗に触れるなんて大胆ね…溺れても知らないわよ？", "Ahn, touching my scales so boldly... don't blame me if you drown in me~"],
        ["深海のどんな真珠より、私の歌を聴くあなたの瞳が一番綺麗よ。", "More than any pearl in the abyss, your eyes listening to my song shine brightest."],
        ["アビサル・サイレン・アリア！波よ踊り狂いなさい！", "Abyssal Siren Aria! Waves, dance wildly!"],
        ["アンコールはもう終わり？物足りない相手だったわね♪", "No encore left in them? What a disappointing audience♪"],
        ["深淵の歌姫シレーナよ。あなたの心、最後の一滴まで響かせてあげる♪", "I am Sirenna, the Abyssal Tidal Diva. Let me resonate through your heart♪"],
        ["いやんっ、喉を傷つけないで！", "Ahn, watch the throat!"],
        ["歌声が…泡になって消える…", "My song... dissolving into foam..."],
    ),
    "asmodea": V(
        1.10, 164,
        ["ふふ、禁断の果実を味わいに来たのね司令官。遠慮なんていらないわ♡", "Fufu, come to taste forbidden fruit, Commander? No need to hold back♡"],
        ["んっ…そんなに熱心に撫でられたら、私の炎が暴走しちゃうわよ♡", "Mm... if you stroke me so eagerly, my crimson flames will run wild♡"],
        ["七つの大罪すべてを重ねても、あなたを愛する罪には敵わないわ。", "All seven deadly sins combined pale beside the sin of loving you."],
        ["クリムゾン・シン・カタクリズム！燃え尽きなさい！", "Crimson Sin Cataclysm! Burn to cinders!"],
        ["ふふ、甘い絶望の味はどうだったかしら？", "Fufu, how did sweet despair taste?"],
        ["紅蓮の罪姫アスモデアよ。身も心も、私と契約しましょう♡", "Asmodea, Crimson Sin Sovereign. Seal a contract with me, body and soul♡"],
        ["あんっ…乱暴な人ね…！", "Ahn... how rough of you...!"],
        ["紅い炎が…冷めていくなんて…", "My crimson flame... growing cold..."],
    ),
    "azazela": V(
        1.12, 168,
        ["堕ちた星の死神に用？…べ、別に暇だったわけじゃないけど、付き合ってあげる。", "Need a fallen-star reaper? ...I-it's not like I was free, but I'll tag along."],
        ["ひゃっ！？黒い翼は敏感なんだから、急に触らないでよバカ！", "Hya!? My black wings are sensitive, don't grab them out of nowhere, dummy!"],
        ["天界から堕ちてよかったって思ってる。だって地上で、あんたに出会えたから。", "I'm glad I fell from heaven. Because down here... I met you."],
        ["フォールンスター・リーパー！星屑に還れ！", "Fallenstar Reaper! Return to stardust!"],
        ["ふん、堕天使の鎌を甘く見た罰よ！", "Hmph! That's the price for underestimating a fallen angel's scythe!"],
        ["堕星の刈り手アザゼラよ。あんたの敵、全部私が刈り取ってあげる！", "Azazela, the Fallenstar Reaper! Point at your enemies and I'll reap them all!"],
        ["いたっ！調子に乗らないでよ！", "Ow! Don't get cocky!"],
        ["黒い羽根が…散っちゃう…", "My black feathers... are scattering..."],
    ),
    "cassia": V(
        1.12, 172,
        ["薔薇の剣士カシア、参りましたわ。棘に刺さらないよう気をつけてね、司令官。", "Cassia, Phantom Rose Duelist, at your side. Mind the thorns, Commander."],
        ["まあ、薔薇の花びらより優しい指先ですこと…少し照れてしまいますわ。", "Oh my, fingertips gentler than rose petals... you're making me blush."],
        ["私のレイピアが咲かせる赤い薔薇は、すべてあなたへの誓いの花ですわ。", "Every crimson rose bloomed by my rapier is a vow dedicated to you."],
        ["ファントム・ローズ・フィナーレ！華麗に散りなさい！", "Phantom Rose Finale! Scatter gracefully!"],
        ["一輪の乱れもなし。完璧な決闘でしたわ。", "Not a single petal out of place. A flawless duel."],
        ["幻薔薇の決闘者カシア。あなたの名誉のため、この剣を捧げますわ。", "Cassia, Phantom Rose Duelist. For your honour, I offer my blade."],
        ["きゃっ…ドレスが破れますわ！", "Kya... you'll tear my dress!"],
        ["薔薇が…枯れてしまいますわ…", "The roses... are wilting..."],
    ),
    "lumina": V(
        1.15, 178,
        ["星光の刃は曇りなし！司令官、今日も真っ直ぐ斬り開いていこう！", "My starlight blade is crystal clear! Let's cleave straight ahead today, Commander!"],
        ["わわっ！大剣を背負ってる時にくすぐらないでよ、バランス崩れちゃう！", "Wawa! Don't tickle me while I'm carrying my greatsword, I'll lose balance!"],
        ["どんな暗闇でも迷わないよ。あなたが私の北極星になってくれたから。", "I'll never lose my way in the dark—because you became my North Star."],
        ["ルミナ・スターライト・クリーヴ！閃光よ断ち切れ！", "Lumina Starlight Cleave! Flash and sever!"],
        ["星の一閃、決まったね！司令官、見ててくれた？", "Starlight strike nailed it! Did you see that, Commander?"],
        ["星光の大剣士ルミナ・クリーヴ！あなたの未来を切り拓く剣になるよ！", "Lumina Cleave, Starlight Greatsword! I'll carve open your future!"],
        ["うわっ！まだ折れないよ！", "Whoa! My blade won't break!"],
        ["星の光が…かすんでく…", "The starlight... is dimming..."],
    ),
    "mashiro": V(
        1.12, 160,
        ["…雪は静かで好き。司令官の隣も、同じくらい落ち着く。", "...I like the quiet snow. Standing beside you feels just as peaceful."],
        ["ん…頬が冷たい？なら、あなたの掌でもう少し温めて。", "Mm... my cheeks are cold? Then warm them a little longer with your hands."],
        ["氷の花は春に溶けるけれど…あなたへの想いは、ずっと溶けない。", "Ice blossoms melt in spring... yet my feelings for you never melt away."],
        ["白銀魔剣・氷華一閃！凍てつきなさい。", "Frostblossom Spellblade — Frozen Flash! Freeze solid."],
        ["…静寂が戻ったわ。帰りましょう、司令官。", "...Silence has returned. Let's go home, Commander."],
        ["氷華の魔剣士マシロ。…私の刃と魔力、あなたに預ける。", "Mashiro, Frostblossom Spellblade. ...I entrust my blade and magic to you."],
        ["くっ…冷気が乱れる…", "Ngh... my frost wavers..."],
        ["白い雪に…還るだけ…", "Drifting back... into white snow..."],
    ),
    "ru": V(
        1.18, 182,
        ["しーっ、司令官。影の中からずっと護衛してたよ、気づいた？", "Shh, Commander~ I've been guarding you from your shadow this whole time. Notice me?"],
        ["にゃっ！？くノ一の背後を取るなんて、司令官のほうが忍者みたい！", "Nya!? Sneaking up on a kunoichi—Commander, you're more ninja than I am!"],
        ["影は光がないと生まれないの。だから私、ずっとあなたの光にくっついてるね。", "A shadow cannot exist without light. So I'm sticking right beside you forever."],
        ["秘剣・影牙瞬殺！影ごと斬るよ！", "Secret Art: Shadowfang Instant Kill! Severing your very shadow!"],
        ["任務完了っ！ご褒美にお団子食べにいこ、司令官！", "Mission accomplished! Let's go eat sweet dango as my reward, Commander!"],
        ["影牙のくノ一、ルウ参上！音もなく敵を片付けちゃうよ！", "Ru, Shadowfang Kunoichi, reporting in! I'll silence your foes without a sound!"],
        ["ひゃうっ！変わり身が間に合わない！", "Hyau! Too fast for a substitution!"],
        ["影に…潜って休むね…", "Slipping back... into the shadows to rest..."],
    ),
    "stella": V(
        1.10, 164,
        ["天穹の聖盾ステラ・イージス、御前に。いかなる災厄も私が受け止めます。", "Stella Aegis, Celestial Bastion Knight, before you. I shall weather every calamity."],
        ["司令官、勤務中に頭を撫でられるのは…その、兜がなくても恥ずかしいです。", "Commander, patting my head on duty is... w-well, embarrassing even without a helm."],
        ["星座が夜空を守るように、私はあなたの見る夢を永遠に守り続けます。", "Just as constellations guard the night sky, I will guard your dreams forever."],
        ["セレスティアル・イージス・陣開！聖なる壁よ！", "Celestial Aegis Formation! Rise, sacred wall!"],
        ["星の加護は揺るぎません。勝利をあなたに。", "The blessing of the stars stands unbroken. Victory is yours."],
        ["星盾の聖騎士ステラ・イージス。あなたの揺るがぬ砦となりましょう。", "Stella Aegis, Celestial Bastion. Allow me to become your unyielding fortress."],
        ["ぐっ…聖盾はまだ健在です！", "Ngh... the sacred shield still holds!"],
        ["星の盾に…ひびが…申し訳ありません…", "A crack... in the starlight shield... forgive me..."],
    ),
    "yume": V(
        1.14, 164,
        ["ふわぁ…おはよ、司令官。今ね、夢の中でもあなたとデートしてたのよ♪", "Fwaa~ Morning, Commander. I was just on a date with you inside my dream♪"],
        ["んんっ…そこ触ると夢と現実が混ざっちゃう…ふふ、もっと続けて？", "Mmm... touching there blurs dream and reality... fufu, don't stop~"],
        ["悪夢は全部、私の刀で食べてあげる。あなたは甘い夢だけ見ててね。", "My blade will devour every nightmare for you. You only need to dream sweet dreams."],
        ["ドリームウィーバー・ミラージュ！夢幻に眠れ！", "Dreamweaver Mirage! Slumber in illusion!"],
        ["おやすみなさい…いい夢が見られるといいわね♪", "Goodnight~ Hope they have a pleasant dream♪"],
        ["夢紡ぎの剣士ユメよ。今夜からあなたの夢に毎日お邪魔するね♪", "I'm Yume, the Dreamweaver Blade. Starting tonight, I'll visit your dreams every night♪"],
        ["きゃんっ…目が覚めちゃうじゃない！", "Kyan... you'll wake me right up!"],
        ["もうちょっと…眠らせて…", "Let me sleep... just a little longer..."],
    ),
    "kazumi": V(
        1.14, 184,
        ["よっ、司令官！風向きは最高、ガンブレードの弾倉も満タンだよ！", "Yo, Commander! Wind's blowing our way and my gunblade chamber's fully loaded!"],
        ["おっと！引き金に指がかかってる時に驚かせないでってば！あぶないなぁ、もう！", "Whoa there! Don't startle me while my finger's near the trigger! Jeez, you're reckless!"],
        ["風はどこへでも吹くけどさ…私の帰る場所は、あんたの隣って決めてるんだ。", "The wind blows everywhere... yet I've already decided my home is right next to you."],
        ["ストームウィンド・ガンブレード、全弾斉射っ！", "Stormwind Gunblade — Full Burst Volley!"],
        ["ふぅ、風穴あけてやったぜ！次も頼むよ、相棒！", "Phew, blew 'em clean away! Count on me next fight too, partner!"],
        ["疾風の銃剣士カズミだ！遠距離も近距離も、まとめて任せておきな！", "Kazumi, Stormwind Gunblade! Up close or from afar, leave the whole field to me!"],
        ["ちっ、かすり傷だよ！", "Tch, barely a graze!"],
        ["風が…止まっちまったか…", "Guess the wind... died down..."],
    ),
    "lunar": V(
        1.10, 164,
        ["三日月が昇ったわね、司令官。今夜の狩り、静かに始めましょう。", "The crescent moon is high, Commander. Let tonight's hunt begin in silence."],
        ["っ…耳元に息を吹きかけないで。月影の狩人が動揺するでしょう…", "Ah... don't breathe so close to my ear. Even a moonlit hunter loses composure..."],
        ["満ち欠けする月と違って、あなたに向けるこの想いだけはいつも満月よ。", "Unlike the waxing and waning moon, my devotion to you is forever full."],
        ["クレセント・エクリプス・ハント！月影に沈め！", "Crescent Eclipse Hunt! Sink beneath moonshadow!"],
        ["月光が獲物を捉えたわ。逃がしはしない。", "Moonlight caught its quarry. None escape."],
        ["月蝕の狩人ルナール。闇夜を駆ける刃として、あなたに仕えるわ。", "Lunar, Crescent Eclipse Hunter. As a blade racing through night, I serve you."],
        ["くっ…月が雲に隠れた隙に…！", "Tch... striking while clouds veiled the moon...!"],
        ["月明かりが…消えていく…", "The moonlight... fades to black..."],
    ),
    "noel": V(
        1.16, 174,
        ["冬のルーンがキラキラ光ってるよ、司令官！今日は雪魔法の実験日和だね！", "My winter runes are sparkling, Commander! Perfect weather for snow-magic experiments!"],
        ["ひゃあっ！マフラー引っ張っちゃダメ〜！首元が一番くすぐったいんだから！", "Hyaa! No pulling my scarf~! My neck is super ticklish, you know!"],
        ["どんな吹雪の夜でもね、あなたと手を繋いでると春みたいにポカポカするんだよ。", "Even on the stormiest blizzard night, holding your hand feels warm like spring."],
        ["ウィンター・ルーン・ブリザード！結晶よ弾けろ！", "Winter Rune Blizzard! Shatter, frost crystals!"],
        ["やったぁ！雪のルーン、大成功だよ司令官！", "Yay! My snow runes worked like a charm, Commander!"],
        ["冬ルーンの魔導士ノエルだよ！冷たくて可愛い魔法、いっぱい見せてあげるね！", "I'm Noel, Winter Rune Enchantress! Watch me cast lots of cool and cute magic!"],
        ["わわっ、ルーンが割れちゃう！", "Wawa, my runes will crack!"],
        ["雪だるまみたいに…溶けちゃうぅ…", "Melting away... like a little snowman..."],
    ),
    "osuri": V(
        1.12, 170,
        ["翡翠の蓮は泥に染まらず、私の刃は迷いに染まらない…ご命令を、主様。", "A jade lotus stays unstained, and my blade knows no hesitation... Your orders, my lord."],
        ["あっ…主様、そのように髪を梳かれては…暗殺者の仮面が剥がれてしまいます。", "Ah... my lord, if you stroke my hair like that... my assassin's mask slips away."],
        ["命を奪うためだけに鍛えたこの手が、今はあなたを守る温もりを知りました。", "These hands trained only to take lives have learned the warmth of protecting you."],
        ["翡翠蓮華・絶影斬！音もなく散りなさい！", "Jade Lotus — Severing Shadow Slash! Scatter without a sound!"],
        ["一太刀にて決着。主様のお手を煩わせるまでもありません。", "Settled in a single stroke. No need to trouble your hands, my lord."],
        ["翠蓮の刺客オスリ。我が影と刃、今日より主様に捧げます。", "Osuri, Jade Lotus Assassin. From this day forth, my shadow and blade are yours."],
        ["くっ…不覚を取りました…！", "Ngh... careless of me...!"],
        ["主様…どうか、ご無事で…", "My lord... please stay safe..."],
    ),
    "scarlet": V(
        1.10, 168,
        ["照準完了よ、司令官。帝国の紅き狙撃手からは、一ミリたりとも逃げられないわ。", "Target locked, Commander. Not a millimetre escapes the Imperial Crimson Sniper."],
        ["こら、スコープを覗いてる時に肩を抱かないで…心拍数が上がって狙いが狂うでしょ。", "Hey, don't wrap your arm around me while I'm sighting... my pulse jumps off target."],
        ["千里先の標的は撃ち抜けても、隣にいるあなたの視線からは逃げられないわね。", "I can snipe a mark a thousand miles out, yet I can't dodge your gaze right beside me."],
        ["インペリアル・クリムゾン・ショット！心臓を撃ち抜く！", "Imperial Crimson Shot! Straight through the heart!"],
        ["ワンショット・ワンキル。弾薬の無駄遣いは嫌いなの。", "One shot, one kill. I despise wasting ammunition."],
        ["紅帝の狙撃手スカーレット・インペリア。戦場のすべてを私の射程に収めるわ。", "Scarlet Imperia, Crimson Sniper. Every inch of the battlefield lies in my sights."],
        ["ちっ…風を計算し損ねたわ！", "Tch... misjudged the crosswind!"],
        ["最後の弾丸は…あなたに託すわ…", "My final round... I leave to you..."],
    ),
    "sora": V(
        1.14, 180,
        ["宵闇の風と紫電が鳴ってる…行こう司令官、夜空は私たちのステージだ！", "Dusk wind and violet lightning are humming... Let's roll, Commander—the night sky is ours!"],
        ["ひゃっ！背中の翼に電気が走ってるから、触るとビリッてするよ…って、平気なの！？", "Hya! Static's coursing through my wings, you'll get zapped—wait, you don't mind!?"],
        ["夜が明けるのが怖くなくなったんだ。どんな夜でも、あなたが隣を飛んでくれるから。", "I'm not afraid of nightfall anymore—because you fly right beside me through the dark."],
        ["ダスクウィング・サンダーダイヴ！夜空を裂け！", "Duskwing Thunder Dive! Tear across the night sky!"],
        ["紫電一閃！夜の空で私より速い奴なんていないよ！", "Violet lightning flash! Nobody outflies me under the night stars!"],
        ["宵翼の夜刃ソラ・ナイトフォール！雷より速く駆けつけたよ、よろしくね！", "Sora Nightfall, Duskwing Nightblade! Arrived faster than lightning—count on me!"],
        ["うわっ、痺れたぁ…！", "Whoa, that stung...!"],
        ["翼の稲妻が…消えてく…", "The lightning in my wings... is fading..."],
    ),
    "maxima": V(
        1.08, 162,
        ["重装要塞マキシマ、展開完了！どんな砲撃だろうと私が全部弾き返してやるわ！", "Titanium Fortress Maxima deployed! Bring any bombardment—I'll bounce it all back!"],
        ["おいおい司令官、装甲じゃなくて頬っぺたをつつくのは反則だろ…顔が熱くなる！", "Hey now, Commander, poking my cheek instead of my armour is cheating... makes me blush!"],
        ["最強の装甲にも弱点が一つだけできたわ。…あんたに優しくされることよ、バカ。", "Even the toughest titanium armour found one weak spot... you being sweet to me, dummy."],
        ["チタニウム・フォートレス・スラム！粉々に砕けろ！", "Titanium Fortress Slam! Shatter to pieces!"],
        ["ハッ！私の装甲を抜ける奴なんて百年早いのよ！", "Ha! Anyone hoping to pierce my armour is a hundred years too early!"],
        ["鋼鉄の守護要塞マキシマよ！あんたは私の後ろで安心して指揮してなさい！", "I'm Maxima, Titanium Fortress Guard! Stand behind me and command without worry!"],
        ["ぐっ、いい重さじゃないの！", "Guh, nice heavy punch!"],
        ["装甲圧…限界突破…くそっ…", "Armour pressure... past critical... damn..."],
    ),
    "miyu": V(
        1.22, 186,
        ["きらきら星のリズムに合わせて〜♪ 司令官、ミユの応援ソング聴いてくれる？", "In tune with the twinkling stars~♪ Commander, wanna hear Miyu's cheer song?"],
        ["きゃあっ♪ ほっぺぷにぷにしないで〜、歌ってる途中で笑っちゃうよぉ！", "Kyaa♪ Don't squish my cheeks~, you'll make me giggle right in the middle of my song!"],
        ["ミユの一番大事なラブソングはね、ステージじゃなくてあなた一人だけに歌うんだよ♡", "Miyu's most precious love song isn't for the stage—it's sung for you alone♡"],
        ["スターソング・ハーモニー！みんなに光の祝福を〜♪", "Starsong Harmony! Starlight blessings for everyone~♪"],
        ["いぇーい、大合唱で大勝利〜！アンコールいくよっ♪", "Yay, grand chorus victory~! Ready for an encore♪"],
        ["星歌のハーモニスト、ミユだよっ♪ みんなの力を百倍にしちゃうからね！", "Miyu, the Starsong Harmonist, is here♪ I'll boost everyone's power a hundredfold!"],
        ["ふぇぇん、音が外れちゃう〜！", "Fween, knocked me off pitch~!"],
        ["マイクの灯りが…消えちゃうよぉ…", "The light on my mic... is going out..."],
    ),
    "mona": V(
        1.12, 166,
        ["水鏡の星盤にあなたの姿が映っていたわ、司令官。今日も運命通りね。", "Your reflection appeared in my astral water-mirror, Commander. Right on fate's schedule."],
        ["あらっ…鏡の水面を揺らさないで。私のドキドキまで波紋になってバレちゃうじゃない。", "Oh my... don't ripple the mirror's water. You'll expose the pounding of my heart too."],
        ["何千通りの未来を鏡で覗いたけれど、私が幸せそうに笑う未来には必ずあなたがいたわ。", "I peered into thousands of futures, and every future where I smiled had you beside me."],
        ["アストラル・ミラー・リフレクション！星の潮流よ降り注げ！", "Astral Mirror Reflection! Cascade, astral tide!"],
        ["鏡が映した通りの結末ね。お見事よ、司令官。", "Just the ending my mirror foretold. Splendidly done, Commander."],
        ["星鏡の魔女モナ。水と星が織りなす神秘、あなたの采配に捧げるわ。", "Mona, Astral Mirror Witch. The mysteries of water and stars are yours to command."],
        ["きゃっ…鏡にひびが入るわ！", "Kya... you'll crack my mirror!"],
        ["水鏡が…砕けて散るわ…", "The water mirror... shatters away..."],
    ),
}


# ---------------------------------------------------------------------------
# INTERACTIVE HERO CLICK DIALOGUES (data/hero_tap_dialogs.json)
# Each new hero has unique zone-aware lines ("head", "body", "legs") plus a mini
# interactive 2-choice dialogue moment triggered when clicking/interacting with her!
# ---------------------------------------------------------------------------
HERO_TAP_DIALOGS = {
    "zara": {
        "head": ["Touching the crown of the Void Empress? ...Strange how warm your hand feels.", "Hmph. Only you are permitted to pat eternity itself."],
        "body": ["Careful, Commander. Lean any closer and my gravity will never let you go.", "Fufu... staring into the cosmic abyss? The abyss is staring right back at you."],
        "legs": ["Kneeling before your Empress? Good—Wait, don't tickle my ankle!", "Step lightly. Even stars bend beneath my heels."],
        "prompt": ["Even eternity feels fleeting beside you. Tell me, Commander—what do you seek in my Void?", ["\"A future with you.\"", "\"Unstoppable power.\""], ["Fufu... greedy mortal. Very well—I grant you both myself and eternity.", "Power? Then stand beside my throne and watch creation bow."]],
    },
    "bellona": {
        "head": ["A-a head pat during inspection?! My helmet isn't hiding my blush at all!", "Mm... thank you, Commander. Even an iron wall likes feeling appreciated."],
        "body": ["Citadel armour thickness: maximum! ...Wait, why does my heart still race when you tap there?!", "Reporting! Morale just rose by two hundred percent!"],
        "legs": ["My greaves are braced! Nothing can knock me down—except maybe you teasing me!", "C-Commander, eyes up front during formation drills!"],
        "prompt": ["My shield has no cracks, Commander. Want to test my defense or take a break together?", ["\"Rest your shield beside me.\"", "\"Show me your strongest stance!\""], ["...Yes, sir. Setting the greatshield down—just for a few quiet minutes with you.", "Hah! Watch closely—nothing in this world gets past Bellona Bulwark!"]],
    },
    "helia": {
        "head": ["Ehehe, patting my head makes my halo glow twice as bright!", "Careful, I'm warm like morning sunshine—don't get dazzled!"],
        "body": ["Hey~ That tickles my wings! Look, golden feathers are fluttering everywhere!", "Feeling cold, Commander? Come hug your personal sun!"],
        "legs": ["Ready to leap into the dawn sky whenever you give the word!", "Whoa! Don't tug my ankle ribbon, I'll tumble out of the air!"],
        "prompt": ["The sun is shining just for us! Where should I fly you today, Commander?", ["\"Above the clouds, just us two.\"", "\"Straight to the front lines!\""], ["Hold tight to me then—nobody above the clouds can interrupt us!", "That's the spirit! My solar spear is already blazing!"]],
    },
    "sirenna": {
        "head": ["Ara~ Stroking a siren's hair? Careful, that's how sailors fall hopelessly in love♪", "Mm... your hand feels like warm sunlight reaching the ocean floor."],
        "body": ["Fufu, listening to my heartbeat or my melody? Both are beating in your rhythm~", "Naughty Commander~ Touching a diva without buying a front-row ticket first?"],
        "legs": ["Even on land, my steps flow like ocean waves. Care to dance?", "Ahn~ Careful, the seafoam lace is delicate!"],
        "prompt": ["I'm composing a private aria tonight, Commander. What mood would you like me to sing?", ["\"Something gentle, just for me.\"", "\"A song that turns the tide of battle!\""], ["Fufu, close your eyes then... this lullaby belongs only to your ears♪", "Then listen as the whole ocean rises at our command!"]],
    },
    "asmodea": {
        "head": ["Mm♡ Stroking my horns so tenderly... are you trying to tame a Sin Sovereign?", "Careful, darling—keep spoiling me and I won't let you leave tonight♡"],
        "body": ["Fufu, drawn to the heat? My flames only burn those I dislike~", "Ahn... your touch is far more intoxicating than any mortal temptation."],
        "legs": ["Admiring my heels, Commander? Come closer, I don't bite... hard♡", "Oh my, bold eyes you have. I adore honesty."],
        "prompt": ["A contract with Asmodea grants your deepest wish, darling. What shall we seal tonight?", ["\"Stay by my side forever.\"", "\"Burn every obstacle in our path.\""], ["Fufu♡ Signed upon your lips—now you're mine for eternity.", "Gladly! Watch the battlefield turn into our crimson garden!"]],
    },
    "azazela": {
        "head": ["H-hey! Stop ruffling my hair like I'm some stray angel! ...I didn't say stop completely!", "Ugh, why is your hand so warm?! It's messing up my cool reaper vibe!"],
        "body": ["D-don't poke my wings! Fallen feathers are super sensitive, idiot!", "W-what are you staring at?! My scythe is over HERE!"],
        "legs": ["I'm not tripping! These boots were made for sky-reaping!", "Hya! Warn a girl before you tap down there!"],
        "prompt": ["Hmph, since you keep clicking on me, you obviously want something! Spit it out!", ["\"I just wanted to see your smile.\"", "\"Let's go sharpen your scythe.\""], ["M-my smile?! Idiot, don't say stuff like that out of nowhere... *blush*", "Oh! Now you're talking! Come on, watch my new crescent swing!"]],
    },
    "cassia": {
        "head": ["Oh my~ Adjusting the rose in my hair, Commander? How chivalrous of you.", "Fufu, even the proudest duelist melts under a gentle touch like yours."],
        "body": ["En garde! ...Oh, it's only you. My guard seems to slip whenever you're near.", "Careful of the rose brooch—though its thorns never prick someone I cherish."],
        "legs": ["Footwork is the soul of fencing! Would you care for a waltz instead?", "Kya! That was an unannounced lunge, Commander!"],
        "prompt": ["A duelist fights best with a clear pledge. To whom should I dedicate today's rose?", ["\"Dedicate it to our bond.\"", "\"To flawless victory!\""], ["Gladly, my Commander. This crimson rose blooms solely for you.", "Magnificent! Watch my blade paint a masterpiece on the field!"]],
    },
    "lumina": {
        "head": ["Ehehe, head pats recharge my starlight faster than resting!", "Careful of my hairpins—they sparkle extra bright when I'm happy!"],
        "body": ["Whoa! Testing my core balance? Solid as a shooting star!", "My heart's shining almost as bright as my greatsword right now!"],
        "legs": ["Ready to dash across the battlefield in one bound!", "Hey, haha, that tickles!"],
        "prompt": ["Look how bright my starlight blade is glowing! Want to make a wish on it?", ["\"Wish that we always fight together.\"", "\"Wish for a critical strike!\""], ["Wish granted! No matter where the stars lead, I'm right beside you!", "Leave it to me—one flash and the boss won't know what hit 'em!"]],
    },
    "mashiro": {
        "head": ["...Mm. Your palm is warm. Snowflakes melt right away on my hair when you touch me.", "Just a little longer... please don't pull your hand back yet."],
        "body": ["My pulse feels faster than usual. Is this... because of your warmth?", "Careful—my frost blade chills the air, so stay close to me."],
        "legs": ["Snow crunches softly underfoot... I like walking in step with you.", "...! You surprised me, Commander."],
        "prompt": ["...It's snowing quietly. What would you like to do together, Commander?", ["\"Share a warm cup of tea.\"", "\"Practice spellblade forms.\""], ["...Warm tea with you sounds wonderful. My hands already feel warmer.", "Understood. Watch the frost blossoms bloom along my edge."]],
    },
    "ru": {
        "head": ["Nyaa~ Head pats?! A kunoichi's greatest weakness has been discovered!", "Ehehe, scratch behind my ears—I mean, my headband—one more time!"],
        "body": ["Poof! Smoke bomb—aw, you caught me before I could vanish!", "Hidden kunai check: all accounted for! Heart rate check: super fast!"],
        "legs": ["Silent ninja footwork! Tip-toe, tip-toe~", "Hyau! Don't grab a ninja's ankle, I'll drop from the ceiling!"],
        "prompt": ["Psst, Commander! Secret ninja report—I've got free time! What's my covert mission?", ["\"Sneak off for sweet dango together.\"", "\"Scout the enemy backline!\""], ["Best mission EVER! My lips are sealed—unless there's sweet soy glaze!", "Roger that! Blink once and their backline's already gone!"]],
    },
    "stella": {
        "head": ["C-Commander... patting a knight's head in full regalia is against protocol... yet comforting.", "May the starlight bless the hand that guides us."],
        "body": ["My celestial breastplate never wavers—though your closeness tests my composure!", "Stand right behind me whenever danger approaches."],
        "legs": ["Planted firm like a pillar of heaven!", "Oh! Forgive me, you startled me for a heartbeat."],
        "prompt": ["The night watch is calm, Commander. How may your Celestial Bastion serve you?", ["\"Keep me company under the stars.\"", "\"Fortify our frontline defense.\""], ["...Nothing would honour me more than watching the constellations beside you.", "At once! Neither blade nor spell shall breach our formation!"]],
    },
    "yume": {
        "head": ["Mmm~ Keep patting my head like that and I'll fall asleep right on your shoulder♪", "Fufu, soft hands... feels just like the dream I had last night~"],
        "body": ["Poke me again and I'll pull you straight into a daydream with me♪", "Are you checking if I'm real or an illusion? Touch closer and find out~"],
        "legs": ["Floating half in a dream makes footsteps light as clouds~", "Kyan! That woke me right up, naughty Commander!"],
        "prompt": ["Yawn~ Come rest a moment, Commander. What kind of dream shall I weave for you?", ["\"A cozy dream with you in it.\"", "\"A dream where our enemies fall asleep!\""], ["Hehe, rest your head right here then... I'm already in it♪", "Leave it to Yume—one swing and they won't wake till tomorrow!"]],
    },
    "kazumi": {
        "head": ["Haha, watch the hair! The wind took ten minutes to style it this cool!", "Aw, alright, a pat from my favourite partner isn't half bad!"],
        "body": ["Careful, gunblade holster's strapped right there! Always ready to draw!", "Feeling the breeze? Stick with me and you'll never get bogged down!"],
        "legs": ["Light boots, fast draw—that's how a wind-runner fights!", "Whoa! Testing my reflexes, boss? Nearly jumped ten feet!"],
        "prompt": ["Gunblade's polished and gleaming! How do you want me fighting next round, partner?", ["\"Watch my back and stay safe.\"", "\"Go full throttle with wind shots!\""], ["Heh, deal! We go out together and we come back grinning together!", "Haha, music to my ears! Full burst coming right up!"]],
    },
    "lunar": {
        "head": ["...Stroking a hunter's head under the crescent moon? You truly fear nothing.", "Mm... quiet moments like this make the long night worth enduring."],
        "body": ["My cloak Drinks in the moonlight—stay beneath it if you wish to hide from the world.", "Your pulse is calm. Good. Mine... is slightly less calm near you."],
        "legs": ["Not even dry leaves rustle beneath my stride.", "...! Fast reflexes, Commander. You caught me off guard."],
        "prompt": ["The eclipse approaches, Commander. Where should I turn my crescent blades?", ["\"Stay close and guard my shadow.\"", "\"Hunt down their strongest threat.\""], ["As you wish. Until dawn breaks, I am bound to your shadow.", "Consider the target already marked by moonlight."]],
    },
    "noel": {
        "head": ["Ehehe~ Your hand is so warm! Careful or you'll melt the snowflakes in my hair!", "More head pats please! It charges up my winter rune power!"],
        "body": ["Look, look! When you tap me, tiny ice sparkles pop out like fireworks!", "Hyaa! Cold hands?! Wait—yours are actually super toasty!"],
        "legs": ["Snow boots laced tight! Ready to skate right into spell range!", "Wawa! Don't trip me, I'll spill my rune pouch!"],
        "prompt": ["Ta-da! I carved a brand-new frost rune! Want to see what it does, Commander?", ["\"Make snow flowers fall around us!\"", "\"Freeze the enemies solid!\""], ["Yay, look up! Twinkling snow petals that don't feel cold at all!", "Hehe, icy spellblade mode activated! Nobody's moving an inch!"]],
    },
    "osuri": {
        "head": ["M-my lord... receiving praise like this makes my heart stray from silent discipline...", "Your hand is gentle... like spring wind over a lotus pond."],
        "body": ["My blades are hidden within my sleeves—please be careful where you reach, my lord!", "...Even trained shinobi blush when looked at so earnestly."],
        "legs": ["Swift enough to cross water ripples without sinking.", "Ah! My lord, you startled your own shadow guard!"],
        "prompt": ["No eyes watch us now, my lord. What command do you have for Osuri?", ["\"Drop your guard and relax with me.\"", "\"Eliminate our foes swiftly.\""], ["...Yes, my lord. Beside you, I need no mask at all.", "By the jade lotus—it shall be done in a single breath."]],
    },
    "scarlet": {
        "head": ["Hmph... messing up an Imperial officer's hair? Lucky for you I allow special privileges.", "Mm... not bad, Commander. Steady hands—you'd make a fine spotter."],
        "body": ["Careful around the crimson coat—spare high-calibre rounds are lined inside.", "Trying to distract the empire's sharpest sniper? ...It's working."],
        "legs": ["Kneeling firing stance requires rock-steady poise. Don't poke!", "Hey! Eyes on the tactical map, Commander—or at least on my eyes!"],
        "prompt": ["Crosshairs calibrated. Give me my firing priority, Commander.", ["\"Cover me—you're my most trusted partner.\"", "\"Take out their backline in one shot.\""], ["Fufu... hearing that makes every battle worth fighting. Nobody touches you while I'm aiming.", "Target acquired. One pull of the trigger and they're history."]],
    },
    "sora": {
        "head": ["Hehe, feel that tingle? That's happy static electricity!", "Pat me more and my wings start flapping on their own!"],
        "body": ["Zap~! Gotcha! Just kidding, I dialled the voltage way down for you!", "My heart beats at lightning speed whenever we talk like this!"],
        "legs": ["Ready for take-off in three, two, one—!", "Whoa! Careful, I almost kicked into supersonic dash!"],
        "prompt": ["Night breeze feels awesome! Wanna race across the rooftops or talk strategy?", ["\"Fly with me under the stars.\"", "\"Strike like lightning in battle!\""], ["Woohoo! Grab my hand—I'll show you the prettiest view above the clouds!", "You got it! Fast, flashy, and undefeated!"]],
    },
    "maxima": {
        "head": ["H-hey! Stop patting me like I'm cute! I'm a heavy-armoured fortress, got it?!", "...Ugh, fine, two more pats. Don't grin like that!"],
        "body": ["Go ahead, knock on the plating! Solid titanium—zero dents!", "W-wait, that spot isn't armoured, don't poke my waist!"],
        "legs": ["Hydraulic stabilizers locked! Not even a dragon tail can sweep me!", "Hey! Quit testing my knee joints!"],
        "prompt": [" Shields are at 100%, Commander! What's our next move?", ["\"Take a breather—you've earned it.\"", "\"Hold the front line for everyone!\""], ["...Oh. Thanks, boss. Sitting down next to you feels lighter than taking off my armour.", "Leave it to Maxima! Not a scratch reaches the squad!"]],
    },
    "miyu": {
        "head": ["Ehehe~ Head pats feel like applause straight to my heart♪", "Careful of my star ribbon! It wiggles when I'm super happy!"],
        "body": ["La-la-la~♪ Oh! Tapping out a beat on my shoulder, Commander?", "Hehe, hug recharge complete! Ready to sing three encores!"],
        "legs": ["One-two, step-turn! Practising my idol stage choreo!", "Kyaa! You nearly made me miss a step, silly Commander♪"],
        "prompt": ["Mic check, one-two~♪ Who gets Miyu's special spotlight buff right now?", ["\"Sing a duet with me!\"", "\"Cheer on the whole team!\""], ["Yay!! Best duet in the galaxy—our hearts are totally in harmony♡", "Here goes~! Everyone's attack and spirits, soar to the stars♪"]],
    },
    "mona": {
        "head": ["Oh my~ Mind the witch's hat, Commander... though your touch is lovely.", "Fufu, the stars foretold you'd spoil me today."],
        "body": ["Peer into my water mirror closely—do you see who occupies my thoughts?", "Ah... touching my astral shawl sends starlight ripples everywhere~"],
        "legs": ["Treading across starlit water takes grace, you know.", "Kya! You nearly splashed my scrying basin, Commander!"],
        "prompt": ["My astral mirror shows two auspicious paths today. Which destiny do you choose?", ["\"A quiet evening gazing at reflections with you.\"", "\"An overwhelming arcane tide in battle.\""], ["Fufu, my favourite prophecy came true. Sit closer to the mirror with me.", "Then watch the stars drown our enemies in radiant tide!"]],
    },
}


# ---------------------------------------------------------------------------
# 21 NEW HEROES — Bond Memories (3 Episodes Each)
# ---------------------------------------------------------------------------
HERO_MEMORIES = {
    "zara": [
        ep("Crown of Nothingness", ("zara", "Before I came here, I sat alone where stars go to die. Silence for eons."), (C, "Isn't it loud in our camp?"), ("zara", "Loud, messy, fleeting... and utterly fascinating. Especially you.")),
        ep("Gravity of One", ("zara", "Look at this dark orb. Anything that touches it vanishes into the Void."), (C, "Yet you're holding my hand safely."), ("zara", "Because I bent the laws of my own cosmos so nothing may ever erase you.")),
        ep("Eternal Orbit", ("zara", "Empires rise and crumble in a blink to me, Commander."), (C, "Will you grow tired of us too?"), ("zara", "Never. For the first time in eternity, I found a star worth orbiting forever.")),
    ],
    "bellona": [
        ep("Weight of the Shield", ("bellona", "Rookies tried lifting my greatshield today. Three of them together couldn't budge it."), (C, "How do you carry it all day?"), ("bellona", "A shield feels light when what stands behind it is precious to you.")),
        ep("Dents and Medals", ("bellona", "Every gouge on this iron face marks a comrade who made it home alive."), (C, "Don't forget to protect yourself too."), ("bellona", "...Nobody tells the fortress to stay safe. Thank you, Commander.")),
        ep("Behind the Bulwark", ("bellona", "I took off the gauntlets tonight. My hands are calloused from years on the wall."), (C, "They're the most reliable hands I know."), ("bellona", "...If you hold them like that, I won't want to put the gauntlets back on.")),
    ],
    "helia": [
        ep("First Ray", ("helia", "You're awake before sunrise! Nobody ever beats my morning patrol."), (C, "Wanted to watch the dawn with you."), ("helia", "Hehe, then look east—and don't blame me if I'm glowing brighter than the horizon!")),
        ep("Cooling Feathers", ("helia", "Sometimes I worry my solar aura burns too hot for people nearby."), (C, "It feels warm, never burning."), ("helia", "...You always know how to make my heart soar higher than my wings.")),
        ep("Unsetting Sun", ("helia", "Even the sun has to set when night comes. I used to hate the dark."), (C, "Even at night, you're still shining to me."), ("helia", "Then even at midnight, I'll stay your personal dawn, Commander.")),
    ],
    "sirenna": [
        ep("Song Without Lure", ("sirenna", "In the abyss, sirens sing only to pull ships beneath the waves."), (C, "What about the song you were humming just now?"), ("sirenna", "...You heard that? There was no magic in it. Just my own feelings.")),
        ep("Shell by the Ear", ("sirenna", "Hold this deep-sea shell to your ear. Tell me what you hear."), (C, "Waves... and a soft melody."), ("sirenna", "I recorded a lullaby inside it, so you can hear me whenever you can't sleep♪")),
        ep("Anchored Heart", ("sirenna", "The tide always calls sirens back out to the bottomless sea."), (C, "Will you leave one day?"), ("sirenna", "Fufu, foolish Commander. You've already anchored my heart right here.")),
    ],
    "asmodea": [
        ep("The Tease Backfires", ("asmodea", "I came to tease you until your ears turned red, darling."), (C, "Here, I made your favourite berry tea first."), ("asmodea", "...Unfair. How am I supposed to play the temptress when you spoil me so sweetly?")),
        ep("Warmth vs Flame", ("asmodea", "Sin flames burn hot, yet they never actually warm the one wielding them."), (C, "Then take my coat."), ("asmodea", "Mm... smells like you. I might never give this coat back♡")),
        ep("True Contract", ("asmodea", "Demons write contracts in fine print so they always hold the upper hand."), (C, "What does our contract say?"), ("asmodea", "Just one line, no tricks: my heart is yours, for as long as you'll have me.")),
    ],
    "azazela": [
        ep("Black Feathers", ("azazela", "Stop picking up my shed feathers! Black feathers bring bad luck, you know!"), (C, "This one got me home safe today."), ("azazela", "...S-seriously? Fine! Keep it in your pocket then, dummy!")),
        ep("Rooftop Perch", ("azazela", "I sit on the roof because crowds annoy me. Not because I'm lonely!"), (C, "Mind if I sit quietly too?"), ("azazela", "...Scoot closer. It's windy up here and you'll catch a cold.")),
        ep("Better Than Heaven", ("azazela", "Sometimes angels ask if I regret losing my white wings."), (C, "Do you?"), ("azazela", "Not for a second. White wings never flew me to someone who cares like you.")),
    ],
    "cassia": [
        ep("Thorns and Silk", ("cassia", "People admire the roses on my rapier, yet forget every rose grows thorns."), (C, "Thorns protect what's delicate."), ("cassia", "Oh my... you saw right past my poise in a single glance, Commander.")),
        ep("Midnight Footwork", ("cassia", "Practising lunges under moonlight clears my mind before a campaign."), (C, "Teach me the steps?"), ("cassia", "Gladly. Place your hand here—fencing and waltzing share the exact same heartbeat.")),
        ep("Unwilting Vow", ("cassia", "Cut roses fade in days, so I never gifted one to anyone."), (C, "And this crystal rose?"), ("cassia", "Forged from my own wind mana. So my pledge to you will never wilt.")),
    ],
    "lumina": [
        ep("Polishing Starlight", ("lumina", "Look! If I polish the flat of my greatsword enough, you can see the constellations in it!"), (C, "I see two people grinning back."), ("lumina", "Hehe, my two favourite stars in the whole sky!")),
        ep("Heavy Swing", ("lumina", "People ask why an assassin swings a sword taller than herself."), (C, "Because one clean hit ends the fight?"), ("lumina", "Bingo! Less time fighting means more time hanging out with you!")),
        ep("Guiding Light", ("lumina", "On cloudy nights my blade used to dim a little when I doubted myself."), (C, "It's blindingly bright tonight."), ("lumina", "Because you believe in me, Commander. I never doubt my path anymore.")),
    ],
    "mashiro": [
        ep("First Snow", ("mashiro", "...Look. First snow of the season landed on your sleeve."), (C, "You're smiling, Mashiro."), ("mashiro", "...Am I? My face usually stays frozen. Only you thaw it.")),
        ep("Warm Tea, Cold Blade", ("mashiro", "If I hold a hot teacup too quickly, frost forms on the porcelain."), (C, "Hold my hands first to warm up."), ("mashiro", "...Mm. Slowly warming. Don't let go yet.")),
        ep("Spring Promise", ("mashiro", "I used to fear spring because snow disappears when warmth arrives."), (C, "You won't disappear on my watch."), ("mashiro", "...Then I want to see spring, summer, and every season after—beside you.")),
    ],
    "ru": [
        ep("Ceiling Stakeout", ("ru", "Ta-da! Dropping from the rafters! Your posture at your desk got sloppy, Commander!"), (C, "How long were you up there?!"), ("ru", "Forty-two minutes! You look cute when you're concentrating~")),
        ep("Dango Bribe", ("ru", "A true kunoichi cannot be bribed by any treasure in the realm!"), (C, "I bought three skewers of mitarashi dango."), ("ru", "...Okay, one exception! Commander fights dirty!")),
        ep("Out of the Shadow", ("ru", "Shinobi are taught to stay nameless shadows who never walk in the sun."), (C, "Walk beside me in the sunlight, Ru."), ("ru", "...Yeah! Being seen next to you beats hiding in any shadow!")),
    ],
    "stella": [
        ep("Starlight Polish", ("stella", "Each star crest on my shield represents an oath of knighthood."), (C, "Which one means the most to you?"), ("stella", "The centre star. It stands for protecting the one who holds my trust—you.")),
        ep("Off-Duty Tea", ("stella", "Without my shield at arm's reach, my hands feel strangely restless."), (C, "Hold your teacup with both hands and breathe."), ("stella", "...It's peaceful. You teach a knight how to be human again.")),
        ep("Unbroken Sky", ("stella", "Even if the heavens themselves cracked, I would hold the sky above your head."), (C, "Let's hold it up together."), ("stella", "Together... yes. With you, no burden could ever bring me to my knees.")),
    ],
    "yume": [
        ep("Half-Asleep Patrol", ("yume", "Zzz... three steps left, duck the branch... morning, Commander~"), (C, "Were you patrolling with your eyes closed?!"), ("yume", "Fufu, dream-sight sees clearer than waking eyes—especially when looking for you♪")),
        ep("Tasting Nightmares", ("yume", "You frowned in your sleep last night, so I sliced that bad dream in half."), (C, "No wonder I woke up feeling great."), ("yume", "Bitter nightmares taste sweet once I turn them into your peace of mind~")),
        ep("Waking Dream", ("yume", "I used to prefer sleeping because dreams were kinder than the real world."), (C, "And now?"), ("yume", "Now I hurry to wake up—because the real you is waiting for me here.")),
    ],
    "kazumi": [
        ep("Recoil Tuning", ("kazumi", "Firing a shell mid-slash boosts blade speed by forty percent! Genius, right?"), (C, "Doesn't that wreck your wrist?"), ("kazumi", "Whoa, caught me... alright, help me wrap this wrist tape tight, partner.")),
        ep("Tailwind", ("kazumi", "I drifted through twelve towns before joining your banner. Never stayed long."), (C, "Getting restless here too?"), ("kazumi", "Nah, weirdest thing—for once the wind tells me I'm already where I belong.")),
        ep("Two Barrels, One Promise", ("kazumi", "Inscribed a tiny mark under my gunblade's grip today."), (C, "What's it stand for?"), ("kazumi", "Our squad sign. Means no matter how wild the storm gets, I ride back to you.")),
    ],
    "lunar": [
        ep("Night Vision", ("lunar", "Stay still—there's a step in the dark ahead. Take my hand."), (C, "You can see in pitch darkness?"), ("lunar", "Even the faintest sliver of crescent light is enough when I'm guiding you.")),
        ep("Silver Crescent", ("lunar", "My twin blades hum softly whenever danger lurks within a mile."), (C, "They're completely silent right now."), ("lunar", "Because with you beside me, even my weapons know peace.")),
        ep("Beyond the Eclipse", ("lunar", "An eclipse hides the light, yet the moon never truly leaves the sky."), (C, "Just like you watching over us."), ("lunar", "Always. Even in your darkest hour, reach out and I will be there.")),
    ],
    "noel": [
        ep("Pocket Snowman", ("noel", "Look! I enchanted a tiny snowman that won't melt on your desk!"), (C, "It's saluting me with a twig arm!"), ("noel", "Hehe, I programmed him to cheer you on whenever I'm out on expedition!")),
        ep("Chilly Fingers", ("noel", "Carving ice runes all afternoon froze my fingertips numb... brrr!"), (C, "Come here, let's warm them up."), ("noel", "Waa~ Commander's hands are better than a fireplace!")),
        ep("Warmest Winter", ("noel", "People usually stay indoors and hate winter because of the cold."), (C, "You made winter my favourite season."), ("noel", "Ehehe! Then I'll make every winter sparkle just for you forever!")),
    ],
    "osuri": [
        ep("Tea Without Sound", ("osuri", "Your tea has been refreshed, my lord."), (C, "Whoa! I didn't hear the door open at all!"), ("osuri", "Forgive me... shall I wear a tiny bell when off duty so I stop startling you?")),
        ep("Lotus Pond", ("osuri", "In my homeland, jade lotuses bloom only on the clearest nights."), (C, "Like the hairpin you wear?"), ("osuri", "It was my clan's keepsake. Now it reminds me who gave my life new purpose.")),
        ep("Unmasked Heart", ("osuri", "An assassin is taught that attachment dulls the edge of her blade."), (C, "Has yours dulled?"), ("osuri", "No, my lord—protecting you made it sharper and truer than ever before.")),
    ],
    "scarlet": [
        ep("Thousand-Yard Tea", ("scarlet", "Two sugars, stirred counter-clockwise—noticed from the watchtower."), (C, "Please don't snipe-spot my tea habits!"), ("scarlet", "Fufu, old habits die hard when my favourite target is down in the courtyard.")),
        ep("Steady Breath", ("scarlet", "A sniper fires between heartbeats. Total stillness."), (C, "Even when I stand this close?"), ("scarlet", "...Okay, unfair test. Nobody fires straight when their heart skips like this.")),
        ep("Dedicated Round", ("scarlet", "See this golden cartridge on my collar? Never to be chambered in anger."), (C, "What's it saved for?"), ("scarlet", "A flare for the day the war ends—so you can find me first in the crowd.")),
    ],
    "sora": [
        ep("Static Hair", ("sora", "Ack, sorry! Landed too fast and the static made your hair stand up!"), (C, "Yours is sticking up too, Sora."), ("sora", "Pfft—ahahaha! Guess we match now, Commander!")),
        ep("Above the Storm", ("sora", "Whenever thunderclouds scare the townsfolk, I fly above the storm layer."), (C, "What's up there?"), ("sora", "Clear stars and quiet blue moonlight. Next flight, I'm taking you up to see it!")),
        ep("Safe Landing", ("sora", "Flying fast is easy. Finding somewhere you actually want to land is hard."), (C, "Found your landing spot?"), ("sora", "Right beside you, Commander. Best runway in the world.")),
    ],
    "maxima": [
        ep("Workshop Sparks", ("maxima", "Pass me that torque wrench! Boosting my shield generator output by fifteen percent!"), (C, "You've got grease on your nose, Maxima."), ("maxima", "W-what?! Don't wipe it off with your thumb like that, idiot—warn me first!")),
        ep("Heavy Step, Soft Heart", ("maxima", "A kitten fell asleep inside my spare gauntlet in the hangar today."), (C, "So that's why you fought bare-handed earlier?!"), ("maxima", "S-shut up! Couldn't wake the little guy, alright?! Don't tell anyone!")),
        ep("Unbreakable Core", ("maxima", "Armour plates can be replaced, Commander. The person inside can't."), (C, "That's why I worry about you."), ("maxima", "...Yeah. Knowing you're waiting back at camp makes me invincible.")),
    ],
    "miyu": [
        ep("Backstage Jitters", ("miyu", "Deep breaths, Miyu... wah, Commander! My knees shake before every big stage!"), (C, "You always look fearless up there."), ("miyu", "Only after I spot you waving from the wings! You're my lucky charm♪")),
        ep("New Lyrics", ("miyu", "Hummed a brand-new chorus today, want a sneak peek?"), (C, "Sounds warmer than your usual pop songs."), ("miyu", "Ehehe, wrote it while thinking of our late-night talks♡")),
        ep("Encore for One", ("miyu", "The stadium lights are off and everyone went home... stay right there."), (C, "Another rehearsal?"), ("miyu", "Nope! A private acoustic encore for my number-one fan in the universe♡")),
    ],
    "mona": [
        ep("Ripples of Fate", ("mona", "My scrying bowl refused to show tomorrow's weather. It only showed two teacups."), (C, "Looks like we're having tea tomorrow."), ("mona", "Fufu, why wait until tomorrow when the kettle is already whistling?")),
        ep("Clouded Mirror", ("mona", "A fortune-teller can read everyone's heart except her own when it's flustered."), (C, "What made you flustered?"), ("mona", "You thanking me with that gentle look, obviously. My mirror steamed right up!")),
        ep("Chosen Star", ("mona", "Fate offers paths, Commander, yet people still choose where they step."), (C, "And your choice, Mona?"), ("mona", "Even without reading a single star, I would choose to walk beside you every time.")),
    ],
}


# ---------------------------------------------------------------------------
# 21 NEW HEROES — Profiles (data/profiles.json)
# ---------------------------------------------------------------------------
HERO_PROFILES = {
    "zara": {"birthday": "12-31", "height": 173, "likes": "Starless nights, black coffee, bold mortals", "dislikes": "Boredom, petty arrogance", "hobby": "Shaping miniature galaxies", "cv": "Voice Lab AI"},
    "bellona": {"birthday": "04-18", "height": 174, "likes": "Fortified walls, hearty stew, polished steel", "dislikes": "Reckless charges, rust", "hobby": "Shield maintenance & chess", "cv": "Voice Lab AI"},
    "helia": {"birthday": "07-21", "height": 169, "likes": "Sunrise flights, citrus tarts, clear skies", "dislikes": "Damp caves, oversleeping", "hobby": "Dawn aerial patrols", "cv": "Voice Lab AI"},
    "sirenna": {"birthday": "06-19", "height": 168, "likes": "Moonlit tides, pearl jewelry, duets", "dislikes": "Dry desert winds, off-key singing", "hobby": "Composing tidal arias", "cv": "Voice Lab AI"},
    "asmodea": {"birthday": "02-14", "height": 171, "likes": "Dark chocolate, velvet cushions, teasing Commander", "dislikes": "Cold tea, dishonest excuses", "hobby": "Perfume blending", "cv": "Voice Lab AI"},
    "azazela": {"birthday": "10-13", "height": 164, "likes": "High rooftops, sweet crepes (secretly), night breezes", "dislikes": "Stuffy sermons, having her wings poked", "hobby": "Feather-charm crafting", "cv": "Voice Lab AI"},
    "cassia": {"birthday": "05-05", "height": 167, "likes": "Crimson roses, Earl Grey tea, clean footwork", "dislikes": "Muddy boots, unchivalrous behaviour", "hobby": "Ballroom fencing & pressing flowers", "cv": "Voice Lab AI"},
    "lumina": {"birthday": "08-15", "height": 163, "likes": "Stargazing, meteor showers, apple pie", "dislikes": "Cloudy nights, gloomy faces", "hobby": "Charting constellations", "cv": "Voice Lab AI"},
    "mashiro": {"birthday": "01-09", "height": 160, "likes": "Fresh snowfall, hot matcha, quiet reading", "dislikes": "Humid heat, loud arguments", "hobby": "Ice-flower sculpting", "cv": "Voice Lab AI"},
    "ru": {"birthday": "09-09", "height": 154, "likes": "Mitarashi dango, high rafters, hide-and-seek", "dislikes": "Squeaky floorboards, bitter medicine", "hobby": "Origami shuriken", "cv": "Voice Lab AI"},
    "stella": {"birthday": "11-23", "height": 172, "likes": "Astral charts, warm milk, honourable vows", "dislikes": "Broken promises, disorder", "hobby": "Night-watch astronomy", "cv": "Voice Lab AI"},
    "yume": {"birthday": "03-15", "height": 162, "likes": "Fluffy pillows, lavender scent, afternoon naps", "dislikes": "Alarm bells, nightmares", "hobby": "Dream-journal sketching", "cv": "Voice Lab AI"},
    "kazumi": {"birthday": "08-28", "height": 166, "likes": "Tailwinds, custom gunblades, street yakisoba", "dislikes": "Jammed chambers, sitting still", "hobby": "Gunblade customisation", "cv": "Voice Lab AI"},
    "lunar": {"birthday": "09-29", "height": 168, "likes": "Crescent nights, silver charms, silent forests", "dislikes": "Blinding spotlights, noisy taverns", "hobby": "Moonlit archery & blade meditation", "cv": "Voice Lab AI"},
    "noel": {"birthday": "12-24", "height": 155, "likes": "Hot cocoa, knitted scarves, snow runes", "dislikes": "Slushy mud, melted snowmen", "hobby": "Enchanting miniature snowmen", "cv": "Voice Lab AI"},
    "osuri": {"birthday": "04-27", "height": 165, "likes": "Jade lotuses, green tea, calm ponds", "dislikes": "Perfume that gives away her stealth", "hobby": "Bonsai & calligraphy", "cv": "Voice Lab AI"},
    "scarlet": {"birthday": "11-04", "height": 170, "likes": "Zeroed scopes, espresso, high vantage points", "dislikes": "Crosswinds, wasted ammo", "hobby": "Long-range marksmanship", "cv": "Voice Lab AI"},
    "sora": {"birthday": "07-03", "height": 163, "likes": "Dusk skies, fizzy soda, high-speed dives", "dislikes": "Rubber insulation, cages", "hobby": "Cloud-surfing at twilight", "cv": "Voice Lab AI"},
    "maxima": {"birthday": "05-29", "height": 169, "likes": "Heavy machinery, kittens, spicy curry", "dislikes": "Cheap alloys, being called cute", "hobby": "Tinkering in the armour hangar", "cv": "Voice Lab AI"},
    "miyu": {"birthday": "03-03", "height": 157, "likes": "Singing duets, strawberry parfaits, glowsticks", "dislikes": "Sore throats, singing alone", "hobby": "Writing cheer songs", "cv": "Voice Lab AI"},
    "mona": {"birthday": "10-20", "height": 166, "likes": "Starlit ponds, herbal tea, crystal mirrors", "dislikes": "Muddy water, hasty guesses", "hobby": "Water-mirror stargazing", "cv": "Voice Lab AI"},
}


# ---------------------------------------------------------------------------
# 17 NEW ENEMIES — Expressive Female Anime JP + EN Voice Lines
# ---------------------------------------------------------------------------
def EV(greet, tap, talk, bond, thanks, skill, hurt, ko):
    return {
        "pitch": 1.12,
        "rate": 168,
        "lines": {
            "greet": greet,
            "tap": tap,
            "talk": talk,
            "bond": bond,
            "thanks": thanks,
            "skill": skill,
            "hurt": hurt,
            "ko": ko,
        },
    }


ENEMY_VOICES = {
    "gru": EV(
        ["魔王の骸骨玉座へようこそ…私を倒した責任、とってもらうわよ。", "Welcome to the Dreadbone Throne... you beat me, so take responsibility."],
        ["きゃあああっ！やめてくださいっ、骨の鎧がくすぐったいのよ！", "Kyaaah! Stop that, my bone armour is ticklish!"],
        ["うるさいわね！魔王だって夜には寂しくなるのよ、隣に座りなさい。", "Quiet! Even a Demon Lord gets lonely at night—sit beside me."],
        ["あぁっ…あぁんっ…んっ、気持ちいい…魔王の角を撫でるなんて命知らずね♡", "Ahhh... mm, feels so good... stroking a Demon Lord's horns, how fearless♡"],
        ["なんですかこの貢ぎ物…悪くないわ、玉座の一番近くに飾っておく。", "What's this offering... not bad, I'll keep it right beside my throne."],
        ["いけっ、いけぇっ！ドレッドボーン・リープ！", "Go, go! Dreadbone Reap!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why would you...! Stop that!"],
        ["うぅっ…あぁっ…魔王の冠が…落ちる…", "Uhhh... ahhh... my Demon Lord crown... falls..."],
    ),
    "aeko": EV(
        ["紅角の悪魔アエコよ！あんた、いい闘気してるじゃない！", "I'm Aeko, the Crimson Horn Fiend! You've got some fiery spirit!"],
        ["きゃあああっ！やめてくださいっ、角の根元は弱点なの！", "Kyaaah! Stop, the base of my horns is my weak spot!"],
        ["うるさいっ！悪魔が人間のキャンプで丸くなって何が悪いわけ！？", "Shut up! What's wrong with a fiend curling up by a human campfire!?"],
        ["あぁっ…あぁんっ…んっ、気持ちいい…尻尾が勝手にパタパタしちゃう♡", "Ahhh... mm, feels good... my tail's wagging on its own♡"],
        ["えっ、なんですかこれ！？私に？…へへ、一生宝物にする！", "Wait, what is this!? For me? ...Hehe, I'll treasure it forever!"],
        ["いけっ、いけぇっ！クリムゾン・ホーン・クラッシュ！", "Take this! Crimson Horn Crash!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ouch, why...! Please stop!"],
        ["うぅっ…あぁっ…角の炎が…消えちゃう…", "Uhhh... ahhh... the fire on my horns... fades..."],
    ),
    "orbis_bunny": EV(
        ["ぴょん♪ 軌道砲うさぎ、ターゲットをあなたから護衛対象に変更したよ！", "Hop♪ Orbital Cannon Bunny has switched your tag from target to VIP!"],
        ["きゃあああっ！やめてください〜、うさ耳センサーが過熱しちゃう！", "Kyaaah! Stop~, my bunny-ear sensors are overheating!"],
        ["うるさい通信は全部ミュート！あなたの声だけ受信するね♪", "Muting all noisy channels! Receiving only your voice now♪"],
        ["あぁっ…あぁんっ…耳の後ろ気持ちいい〜♡ 出力上昇しちゃう！", "Ahhh... behind the ears feels amazing~♡ Power output rising!"],
        ["わあ、なんですかこれ！キャノンの中に大事にしまっておくね！", "Whoa, what's this?! I'll store it safely inside my orbital pod!"],
        ["いけっ、いけぇっ！オービタル・バニー・レーザー！", "Fire, fire! Orbital Bunny Laser!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください〜！", "Kyaaah! Ow, why...! Stop~!"],
        ["うぅっ…あぁっ…バッテリー…切れちゃう…", "Uhhh... ahhh... battery... empty..."],
    ),
    "tenchu": EV(
        ["血月の天狗テンチュウ…我が疾風を見切るとは、見事な采配だ。", "Tenchu of the Bloodmoon... reading my gale strikes shows fine command."],
        ["きゃあああっ！やめてくださいっ、黒羽根を逆撫でするな！", "Kyaaah! Stop, don't ruffle my black feathers backward!"],
        ["うるさいぞ…風の音を聞け。今夜は穏やかで悪くない。", "Too loud... listen to the wind. Tonight is calm enough."],
        ["あぁっ…あぁんっ…くっ、気持ちいいなど…天狗の誇りが緩む…", "Ahhh... tch, feeling this good... a tengu's pride is slipping..."],
        ["なんですか、この贈り物は…礼を言う、懐に収めておこう。", "What is this gift... you have my thanks. I shall keep it close."],
        ["いけっ、いけぇっ！天誅・血月疾風斬！", "Strike! Bloodmoon Gale Slash!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…風に乗れぬとは…", "Uhhh... ahhh... my wings fail the wind..."],
    ),
    "undying": EV(
        ["灰の不死者アンダイイングよ…私の魂の灯火、あなたが持つ気？", "I am Undying, Lich Queen of Ash... dare you hold my soul-lantern?"],
        ["やめてください…あぁっ、冷たい肌なのにあなたの手は熱いわ…", "Stop that... ahhh, my skin is cold yet your hand burns so warm..."],
        ["うるさい生者ね…でも、その賑やかさが少しだけ懐かしいわ。", "What a noisy mortal... yet that liveliness feels nostalgic."],
        ["あぁっ…あぁんっ…んっ、気持ちいい…千年ぶりに胸が熱くなるわ♡", "Ahhh... mm, feels wonderful... my chest feels warm after a millennium♡"],
        ["あら、なんですか？死者への供物じゃなくてプレゼント？嬉しいわ。", "Oh, what is this? A present rather than a funeral offering? Lovely."],
        ["いけっ、いけぇっ！アッシュ・ネクロマンシー！", "Rise! Ash Necromancy!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください！", "Kyaaah! Ow, why...! Stop that!"],
        ["うぅっ…あぁっ…また灰に…還るだけ…", "Uhhh... ahhh... returning once more... to ash..."],
    ),
    "vespera": EV(
        ["ふふ、宵毒の女王ヴェスペラよ。ひと刺しで夢中にしてあげる♡", "Fufu, Vespera, Nightsting Matriarch. One sting and you'll be hooked♡"],
        ["やめてください…あんっ、毒針の近くは敏感なのよ…！", "Please stop... ahn, right near my stinger is sensitive...!"],
        ["うるさい子ね〜、じっとしてれば甘い毒だけにしてあげるわ♪", "Noisy darling~ Hold still and I'll only use the sweet venom♪"],
        ["あぁっ…あぁんっ…んっ、気持ちいいわ…毒まで甘く溶けちゃいそう♡", "Ahhh... mm, feels so good... even my venom is melting sweet♡"],
        ["あら、なんですか？素敵な蜜ね、あなたを一番のお気に入りにしてあげる♡", "My, what's this? Lovely nectar—you're officially my favourite♡"],
        ["いけっ、いけぇっ！ナイトスティング・ヴェノム！", "Pierce them! Nightsting Venom!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…翅が…痺れて…", "Uhhh... ahhh... my wings... are numb..."],
    ),
    "bona": EV(
        ["呪いの人形アイドル、ボナだよ♪ 私のステージ、特等席で見せてあげる！", "Cursed Marionette Idol Bona here♪ Front-row seat just for you!"],
        ["きゃあああっ！やめてください〜、操り糸が絡まっちゃうよぉ！", "Kyaaah! Stop~, my marionette strings will tangle!"],
        ["うるさいアンチは呪っちゃうぞ♪ …あ、司令官は推しだから特別ね！", "Noisy hecklers get cursed♪ ...You're my number-one fan though!"],
        ["あぁっ…あぁんっ…なでなで気持ちいい〜♡ 人形なのにドキドキする！", "Ahhh... head pats feel amazing~♡ My doll heart is pounding!"],
        ["えっ、なんですかこれ！差し入れ！？ステージ衣装に飾っちゃうね♪", "Wait, what's this?! Backstage gift!? Pinning it right on my outfit♪"],
        ["いけっ、いけぇっ！マリオネット・カース・アンコール！", "Sing! Marionette Curse Encore!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください〜！", "Kyaaah! Ow, why...! Stop~!"],
        ["うぅっ…あぁっ…糸が切れて…お辞儀しちゃう…", "Uhhh... ahhh... strings cut... curtain call..."],
    ),
    "gilda": EV(
        ["異端の黄金戦乙女ギルダ。天に見放されても、我が槍は折れぬ！", "Gilda, Gilded Valkyrie Heretic. Forsaken by heaven, my spear remains unbroken!"],
        ["きゃあああっ！やめてくださいっ、黄金の羽根はくすぐったいの！", "Kyaaah! Stop, my gilded wings are ticklish!"],
        ["うるさいわね…祈りなど捨てたけれど、あなたの言葉だけは信じてあげる。", "Hush... I abandoned prayer, yet I'll believe in your words."],
        ["あぁっ…あぁんっ…んっ、気持ちいい…こんな優しい手、天界にもなかったわ。", "Ahhh... mm, feels so warm... even heaven knew no touch this gentle."],
        ["なんですか、私に贈り物？…ふん、大事にしてあげるわ。", "What is this, a gift for me? ...Hmph, I'll guard it well."],
        ["いけっ、いけぇっ！ギルデッド・ヘレシー・ランス！", "Pierce! Gilded Heresy Lance!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…黄金の翼が…折れる…", "Uhhh... ahhh... my golden wings... falter..."],
    ),
    "sol": EV(
        ["太陽炉の巨兵ソル、再起動…新たな主としてあなたを登録しました。", "Sunforged Colossus Sol rebooted... registering you as my new master."],
        ["きゃあああっ！やめてください、炉心装甲に触れると熱いですよ！", "Kyaaah! Please stop, touching my solar core plating runs hot!"],
        ["うるさい警報は止めました。あなたのそばでは出力が穏やかになります。", "Silenced the noisy alarms. Near you, my core output calms down."],
        ["あぁっ…あぁんっ…んっ、気持ちいいです…冷却と保温が同時に起きています。", "Ahhh... mm, that feels nice... cooling and warming all at once."],
        ["なんですか、この綺麗な石は…太陽炉の横に飾っておきますね。", "What is this pretty gem... I'll display it beside my solar core."],
        ["いけっ、いけぇっ！サンフォージド・イージス・バースト！", "Ignite! Sunforged Aegis Burst!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…太陽炉が…減衰します…", "Uhhh... ahhh... solar core... dimming..."],
    ),
    "vaelith_nova": EV(
        ["超新星の破壊者ヴァエリス・ノヴァよ！星ごと吹き飛ばされたい？", "Vaelith Nova, Supernova Starbreaker! Want to be blown past the stars?"],
        ["きゃあああっ！やめてくださいっ、星のコアが暴発しちゃうでしょ！", "Kyaaah! Stop that, you'll make my star-core detonate!"],
        ["うるさいわね！爆発ばっかりじゃないわよ、静かに星を見るのも好きなの！", "Quiet! I don't ONLY blow things up—I like stargazing quietly too!"],
        ["あぁっ…あぁんっ…んっ、気持ちいい…超新星みたいに頭が真っ白になる…♡", "Ahhh... mm, feels good... my mind's going white like a supernova...♡"],
        ["えっ、なんですかこれ！可愛いじゃない…燃やさないように気をつけるわ！", "Wait, what's this?! So cute... I'll be super careful not to scorch it!"],
        ["いけっ、いけぇっ！スーパーノヴァ・ブレイカー！", "Erupt! Supernova Breaker!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…星屑に…なっちゃう…", "Uhhh... ahhh... turning to... stardust..."],
    ),
    "wyrm": EV(
        ["深氷の古竜ウィルムよ…氷河のルーンを解いたのはあなたが初めてね。", "I am Wyrm of the Abyssal Frost... you are the first to thaw my runes."],
        ["やめてください…あぁっ、竜の角は一番敏感な場所なのよ…！", "Please stop... ahhh, a dragon's horns are her most sensitive spot...!"],
        ["うるさい吹雪も止んだわね…あなたの隣、思っていたよりずっと温かいわ。", "The noisy blizzard calmed... beside you is far warmer than I imagined."],
        ["あぁっ…あぁんっ…んっ、気持ちいいわ…氷の鱗がとろけてしまいそう♡", "Ahhh... mm, feels lovely... my frost scales feel ready to melt♡"],
        ["あら、なんですか？竜の財宝に新しい一番のお気に入りが増えたわ。", "Oh, what is this? My dragon hoard just gained a new favourite treasure."],
        ["いけっ、いけぇっ！アビサル・ルーン・ブレス！", "Freeze! Abyssal Rune Breath!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…氷河の底へ…眠るわ…", "Uhhh... ahhh... sinking back... into glacial sleep..."],
    ),
    "yvar": EV(
        ["蒼氷炎の魔導士イヴァール。氷と炎、どちらで試されたいかしら？", "Yvar, Frostpyre Runemage. Ice or flame—which trial do you prefer?"],
        ["きゃあああっ！やめてくださいっ、魔導書が落ちちゃうじゃない！", "Kyaaah! Stop that, you'll make me drop my grimoire!"],
        ["うるさいわね、詠唱中よ…って、あなたが相手じゃ集中できないわ。", "Too loud, I'm chanting... though with you watching, I lose focus."],
        ["あぁっ…あぁんっ…んっ、気持ちいい…氷の魔力が熱くなっちゃう…♡", "Ahhh... mm, feels good... my frost mana is burning hot...♡"],
        ["なんですか、これ…栞にぴったりね。毎日開くたびにあなたを思い出すわ。", "What's this... a lovely bookmark. Every page will remind me of you."],
        ["いけっ、いけぇっ！フロストパイア・ルーンストーム！", "Unleash! Frostpyre Runestorm!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…ルーンの火が…消える…", "Uhhh... ahhh... my rune-fire... fades..."],
    ),
    "dra": EV(
        ["がおーっ！竜鱗の格闘娘ドラだよ！力比べなら負けないんだから！", "Rawr! Scaled Drake Brawler Dra here! Nobody beats me in a brawl!"],
        ["きゃあああっ！やめてくださいっ、脇腹の鱗が柔らかいのバレちゃう！", "Kyaaah! Stop, you'll find out the scales on my sides are soft!"],
        ["うるさいな〜、お腹が鳴ったのはトレーニングのせいだよ！お肉ちょうだい！", "Quit teasing~! My stomach growled from training! Gimme meat!"],
        ["あぁっ…あぁんっ…顎の下なでなで気持ちいい〜♡ ゴロゴロ鳴っちゃう！", "Ahhh... chin scratches feel so good~♡ Making me purr like a hatchling!"],
        ["わあっ、なんですかこれ！おやつ！？司令官だいすきっ！", "Whoa, what's this?! Snacks!? Love ya, Commander!"],
        ["いけっ、いけぇっ！ドレイク・クロー・ラッシュ！", "Smash 'em! Drake Claw Rush!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてくださいっ！", "Kyaaah! Ow, why...! Stop!"],
        ["うぅっ…あぁっ…お腹ぺこぺこで…力が出ない…", "Uhhh... ahhh... too hungry... can't stand..."],
    ),
    "snuki": EV(
        ["こんこんっ♪ 雪尾の幻術師スヌキだよ、化かし合いは私の勝ちかな？", "Kon-kon♪ Snowtail Illusionist Snuki here! Did my snow mirage fool ya?"],
        ["きゃあああっ！やめてください〜、ふさふさの雪尻尾を掴まないで！", "Kyaaah! Stop~, don't grab my fluffy snow-tail!"],
        ["うるさい吹雪の夜はね、私の尻尾をマフラーにして温まっていいよ♪", "On noisy blizzard nights, you can wrap my fluffy tail round like a scarf♪"],
        ["あぁっ…あぁんっ…耳も尻尾も気持ちいい〜♡ 幻術が解けちゃうよぉ！", "Ahhh... ears and tail feel amazing~♡ My illusions are popping right off!"],
        ["えへへ、なんですかこれ？油揚げより嬉しいプレゼントだね！", "Ehehe, what's this? Even better than fried tofu—thank you!"],
        ["いけっ、いけぇっ！スノウテイル・ミラージュ！", "Dazzle! Snowtail Mirage!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください〜！", "Kyaaah! Ow, why...! Stop~!"],
        ["うぅっ…あぁっ…雪の中に…かくれんぼ…", "Uhhh... ahhh... hiding back... in the snowdrifts..."],
    ),
    "liewom": EV(
        ["ぽわわ〜♪ 胞子花のいたずらっ子リエウォムだよ、甘い香り嗅いでみる？", "Powawa~♪ Sporebloom Trickster Liewom here, wanna sniff my sweet spores?"],
        ["きゃあああっ！やめてください〜、つつくと眠り胞子がパフッて出ちゃうよ！", "Kyaaah! Stop~, poking me puffs sleepy spores everywhere!"],
        ["うるさい虫さんは眠らせちゃうけど、司令官には元気が出る香りをあげるね♪", "Noisy bugs get put to sleep, while Commander gets energizing floral scent♪"],
        ["あぁっ…あぁんっ…頭のお花なでられると気持ちいい〜♡ 満開になっちゃう！", "Ahhh... patting my head-flower feels lovely~♡ Blooming wide open!"],
        ["わぁ、なんですかこれ〜！綺麗なお水みたいに嬉しい、ありがとう♪", "Waa, what's this~! Refreshing as morning dew—thank you♪"],
        ["いけっ、いけぇっ！スポアブルーム・ヘイズ！", "Puff, puff! Sporebloom Haze!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください〜！", "Kyaaah! Ow, why...! Stop~!"],
        ["うぅっ…あぁっ…花びらが…しぼんじゃう…", "Uhhh... ahhh... my petals... are drooping..."],
    ),
    "pixie": EV(
        ["きらりんっ♪ 朝露の妖精ピクシーだよ！ケガしたらすぐ治してあげるね！", "Kirarin♪ Dewdrop Fairy Pixie here! Scrape your knee and I'll mend it quick!"],
        ["きゃあああっ！やめてください〜、妖精の羽根をつまむと飛べなくなるぅ！", "Kyaaah! Stop~, pinching fairy wings makes me wobble mid-air!"],
        ["うるさいって怒らないで〜、あなたの肩の上、特等席でお気に入りなの♪", "Don't call me noisy~, your shoulder is my favourite perch in camp♪"],
        ["あぁっ…あぁんっ…指先でなでなで気持ちいい〜♡ キラキラ粉が出ちゃう！", "Ahhh... fingertip pats feel wonderful~♡ Sprinkling happy fairy dust!"],
        ["えっ、なんですかこれ！？角砂糖みたいに甘くて可愛いプレゼント、ありがとう！", "Ooh, what's this!? Cute as a sugar cube—thank you so much!"],
        ["いけっ、いけぇっ！デュードロップ・フェアリーヒール！", "Sparkle! Dewdrop Fairy Heal!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください〜！", "Kyaaah! Ow, why...! Stop~!"],
        ["うぅっ…あぁっ…葉っぱの上で…おやすみ…", "Uhhh... ahhh... napping on a leaf..."],
    ),
    "sl_013": EV(
        ["試作防衛人形ＳＬー０１３、起動。…マスターをあなたに更新しました。", "Prototype Sentinel Doll SL-013 online. ...Master authority transferred to you."],
        ["きゃあああっ！やめてください、関節ユニットをくすぐるのは規定外です！", "Kyaaah! Please stop, tickling joint servos violates protocol!"],
        ["うるさいノイズはありません…あなたの心音、とても心地よいリズムです。", "No noisy static detected... your heartbeat has a soothing rhythm."],
        ["あぁっ…あぁんっ…頭部センサー、気持ちいいと記録…もっと撫でてください。", "Ahhh... head sensor logging 'pleasant'... please continue patting."],
        ["なんですか、このリボンは…私の装甲に似合いますか？嬉しいです。", "What is this ribbon... does it suit my plating? Happiness module active."],
        ["いけっ、いけぇっ！センチネル・パルス・ガード！", "Deploy! Sentinel Pulse Guard!"],
        ["きゃあああっ！痛いっ、なんでくれ…！やめてください！", "Kyaaah! Ow, why...! Please stop!"],
        ["うぅっ…あぁっ…スリープモードへ…移行…", "Uhhh... ahhh... entering... sleep mode..."],
    ),
}


def merge_file(filename, new_dict, overwrite=True):
    p = os.path.join(ROOT, "data", filename)
    d = {}
    if os.path.exists(p):
        with open(p, "r", encoding="utf-8") as f:
            d = json.load(f)
    added = 0
    for k, v in new_dict.items():
        if overwrite or k not in d:
            if k not in d:
                added += 1
            d[k] = v
    with open(p, "w", encoding="utf-8") as f:
        json.dump(d, f, ensure_ascii=False, indent=1)
    print(f"{filename}: +{added} new (total {len(d)})")


def main():
    all_voices = {}
    all_voices.update(HERO_VOICES)
    all_voices.update(ENEMY_VOICES)
    merge_file("voice_lines.json", all_voices, overwrite=True)
    merge_file("memories.json", HERO_MEMORIES, overwrite=True)
    merge_file("profiles.json", HERO_PROFILES, overwrite=True)
    merge_file("hero_tap_dialogs.json", HERO_TAP_DIALOGS, overwrite=True)


if __name__ == "__main__":
    main()
