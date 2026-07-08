---
--- Created by pengzhou.
--- DateTime: 2018/4/25 下午3:13
---


local AllServerRankCell = class("AllServerRankCell", function()
    return cc.Layer:create()
end)

function AllServerRankCell:create(idx)
    local view = AllServerRankCell.new()
    Drequire("game.activity.AllServerRank.AllServerRankCell_ui"):create(view, 0)
    return view
end


--{
--    "id"       = "30048116"
--    "location" = "1"
--    "title"    = "4511026"
--    "type"     = "7"
--}

function AllServerRankCell:refreshCell(info , idx)
    self.ui.m_titleLabel:setString(getLang(info.title))
    self.m_info = info

    local picFrame = "BG_yingxiongpinzhikuang_bai.png"
    if info.location == "2" then
        picFrame = "BG_yingxiongpinzhikuang_cheng.png"
    end

    local sf = CCLoadSprite:call("getSF", picFrame)
    if sf then
        self.ui.m_pIconBg:setSpriteFrame(sf)
    end

    local icon = self:getPic()
    if icon then
        local spr = CCLoadSprite:call("createSprite",icon)
        if spr then
            spr:setScale(0.9)
            self.ui.m_pIconPic:addChild(spr)
        end
    end
end

function AllServerRankCell:getPic()

    if not self.typeToPic then
        self.typeToPic = {
            [1] = "ICON_ranking_sd.png",  -- 上期杀敌榜
            [2] = "ICON_ranking_zl.png",  -- 上期战力提升榜
            [3] = "ICON_ranking_tj.png",  -- 上期图鉴点数提升榜
            [4] = "ICON_ranking_lzzl.png", -- 上期领主角色战力提升榜
            [5] = "ICON_ranking_bdzl.png", -- 上期领主训练部队战力榜
            [6] = "ICON_ranking_jgsl.png", -- 上期领主进攻胜利次数榜
            [7] = "ICON_ranking_fysl.png", -- 上期领主防御胜利次数榜
            [8] = nil,
            [9] = nil,
            [10] = nil,
            [11] = "ICON_ranking_sd.png", -- 全服杀敌榜
            [12] = "ICON_ranking_zl.png", -- 全服战力榜
            [13] = "ICON_ranking_tj.png", -- 全服图鉴点数榜
            [14] = "ICON_ranking_lzzl.png", -- 全服领主角色战力榜
            [15] = "ICON_ranking_bdzl.png", -- 全服领主训练部队战力榜
            [16] = "ICON_ranking_jgsl.png", -- 全服领主进攻胜利次数榜
            [17] = "ICON_ranking_fysl.png", -- 全服领主防御胜利次数榜
            [18] = nil,
            [19] = nil,
            [20] = nil,
        }
    end

    return self.typeToPic[tonumber(self.m_info.type)]
end

function AllServerRankCell:isTouched(x, y)
    return isTouchInside(self.ui.m_pTouch ,x,y)
end


return AllServerRankCell