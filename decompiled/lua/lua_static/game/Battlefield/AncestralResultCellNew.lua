local AncestralResultCellNew = class("AncestralResultCellNew", cc.TableViewCell)

local TeamColor = 
{
    cc.c3b(216, 67, 21),
    cc.c3b(239, 108, 0),
    cc.c3b(158, 157, 36),
    cc.c3b(93, 255, 61),
    cc.c3b(68, 134, 21),
    cc.c3b(0, 105, 92),
    cc.c3b(24, 214, 231),
    cc.c3b(25, 149, 224),
    cc.c3b(21, 80, 146),
    cc.c3b(104, 58, 255),
    cc.c3b(106, 27, 154),
    cc.c3b(153, 117, 106),
}

function AncestralResultCellNew:create()
    local cell = AncestralResultCellNew.new()
    Drequire("game.Battlefield.AncestralResultCellNew_ui"):create(cell, 0)
    return cell
end

function AncestralResultCellNew:refreshCell(info, idx)
    if info.tName then
        self.ui.m_titleNode:setVisible(true)
        self.ui.m_userNode:setVisible(false)

        self.ui.m_tNameText:setString(info.tName)

        -- self.ui.m_teamColorBg:setColor(TeamColor[info.index])
        local format = "pubg_banner_%d.png"
        local path = string.format(format, info.index)
        local sf = CCLoadSprite:call("loadResource", path)
        if sf then
            self.ui.m_teamColorBg:setSpriteFrame(sf)
            self.ui.m_teamColorBg:setPreferredSize(cc.size(540, 46))
        end

        -- 52098397=1st 
        -- 52098398=2nd 
        -- 52098399=3rd 
        -- 52098400={0}th

        if info.index == 1 then
            self.ui.m_tRankText:setString(getLang("52098397"))
        elseif info.index == 2 then
            self.ui.m_tRankText:setString(getLang("52098398"))
        elseif info.index == 3 then
            self.ui.m_tRankText:setString(getLang("52098399"))
        else
            self.ui.m_tRankText:setString(getLang("52098400", info.index))
        end
    else
        self.ui.m_titleNode:setVisible(false)
        self.ui.m_userNode:setVisible(true)

        self.ui.m_numspr1:setVisible(false)
        self.ui.m_numspr2:setVisible(false)
        self.ui.m_numspr3:setVisible(false)

        if self.ui["m_numspr" .. info.rank] then
            self.ui["m_numspr" .. info.rank]:setVisible(true)
        end

        local kda = string.join("/", info.kill, info.dead, info.assist)
        self.ui.m_kdaText:setString(kda)
        self.ui.m_rwdText:setString(CC_CMDITOA(info.rwdPoint))
        self.ui.m_armyText:setString(CC_ITOA_K(atoi(info.army)))
        self.ui.m_nameText:setString(info.name)

        local info_pic      = info.pic
        local info_picVer   = atoi(info.picVer)
        local info_uid      = info.uid
        local info_picfraId = info.picfraId or "" 

        local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 38)				
        self.ui.m_headNode:removeAllChildren()
        self.ui.m_headNode:addChild(headIcon)

        -- local format = "Roman_%d.png"
        -- local roman = info.getRomanCb(info.point)
        -- local sf = CCLoadSprite:call("loadResource", string.format(format, roman))
        -- if sf then
        --     self.ui.m_romanSp:setSpriteFrame(sf)
        -- end

        local mineUid = PlayerInfoController:getUid()

        if info.uid == mineUid then
            self.ui.m_kdaText:setColor(cc.c3b(218, 242, 18))
            self.ui.m_rwdText:setColor(cc.c3b(218, 242, 18))
            self.ui.m_armyText:setColor(cc.c3b(218, 242, 18))
            self.ui.m_nameText:setColor(cc.c3b(218, 242, 18))
        else
            self.ui.m_kdaText:setColor(cc.c3b(255, 255, 255))
            self.ui.m_rwdText:setColor(cc.c3b(255, 255, 255))
            self.ui.m_armyText:setColor(cc.c3b(255, 255, 255))
            self.ui.m_nameText:setColor(cc.c3b(255, 255, 255))
        end
    end
end

return AncestralResultCellNew