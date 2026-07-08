--[[
  颜色表：十六进制风格键名 -> { r, g, b }（0~255）
  通过 utils.c3bFromColorKey / utils.c4bFromColorKey 生成 cc.c3b / cc.c4b
  键统一写为 ["XXXXXX"]：Lua 中若以数字开头的十六进制不能作为裸字段名，故全部采用字符串键便于一致维护
  查询时 key 会 string.upper，大小写均可

  色卡检索（搜 hex / 中文 / rgb 均可定位）：
    #B69E77  rgb(182,158,119)  米褐/卡其
    #BCBCBC  rgb(188,188,188)  浅灰
    #D52B2B  rgb(213,43,43)    红
    #12C326  rgb(18,195,38)    绿
    #E9D9A8  rgb(233,217,168)  浅金/米黄
    #FFFFFF  rgb(255,255,255)  白
]]
return {
    ["B69E77"] = {182, 158, 119}, -- #B69E77 rgb(182,158,119) 米褐 卡其 beige tan
    ["BCBCBC"] = {188, 188, 188}, -- #BCBCBC rgb(188,188,188) 浅灰 中灰 light gray
    ["D52B2B"] = {213, 43, 43}, -- #D52B2B rgb(213,43,43) 红 朱红 red
    ["E9D9A8"] = {233, 217, 168}, -- #E9D9A8 rgb(233,217,168) 浅金 米黄 warm beige
    ["12C326"] = {18, 195, 38}, -- #12C326 rgb(18,195,38) 绿 草绿 green
    ["FFFFFF"] = {255, 255, 255}, -- #FFFFFF 白
}
