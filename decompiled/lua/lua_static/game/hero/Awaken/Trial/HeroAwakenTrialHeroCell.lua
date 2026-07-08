-- 英雄觉醒试炼英雄cell
local HeroAwakenTrialHeroCell = class("HeroAwakenTrialHeroCell",
    function()
        return cc.Layer:create()
    end
)

HeroAwakenTrialHeroCell.__index = HeroAwakenTrialHeroCell

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}

function HeroAwakenTrialHeroCell:create(data, idx)
    local ret = HeroAwakenTrialHeroCell.new()
	Drequire("game.hero.Awaken.Trial.HeroAwakenTrialHeroCell_ui"):create(ret)
	if ret:initView(data, idx) then
		return ret
    end
    return nil
end

function HeroAwakenTrialHeroCell:initView(data, idx)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function HeroAwakenTrialHeroCell:refreshCell(data, idx)
    self.idx = idx
    self.info = data
    self.canChoose = data.canChoose
    self.generalId = tostring(data.generalId)
    self.ui.m_sprYes:setVisible(data.isChoose == 1)
    self.ui.m_headNode:removeAllChildren()
    
    if atoi(self.generalId) > 0 then
        local headIcon,configGroup,picParam,sprSize = nil,"","",160
        configGroup = "general_base"
        headIcon = HeroManager.createHeroHead(self.generalId)
        picParam = "type"
        headIcon:setAnchorPoint(0.5, 0.5)
        CCCommonUtilsForLua:setSpriteMaxSize(headIcon, sprSize, false)
        
        self.ui.m_headNode:addChild(headIcon)
        local name  = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.generalId, "name")
        self.ui.m_nameLabel:setString(getLang(name))
        local bgConfigParam = CCCommonUtilsForLua:getPropByIdGroup(configGroup, self.generalId, picParam)
        local sf = CCLoadSprite:call("getSF", HERO_BG[atoi(bgConfigParam)+1])
        if sf then
            self.ui.m_colorSprite:setSpriteFrame(sf)
        end
    end
end

function HeroAwakenTrialHeroCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_colorSprite, x, y) then
        return true
    end
    return false
end

function HeroAwakenTrialHeroCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function HeroAwakenTrialHeroCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end

    if isTouchInsideVis(self.ui.m_colorSprite, x, y) then
        if self.canChoose then
            local dict = CCDictionary:create()
            dict:setObject(CCInteger:create(self.idx+1), "idx")
            dict:setObject(CCString:create("general"), "type")
            CCSafeNotificationCenter:postNotification("MsgHeroAwakenTrialViewSelected", dict)
        else
            LuaController:flyHint("","",getLang("683580"))
        end
    end
end

function HeroAwakenTrialHeroCell:onEnter()
    
end

function HeroAwakenTrialHeroCell:onExit()
    
end

return HeroAwakenTrialHeroCell
