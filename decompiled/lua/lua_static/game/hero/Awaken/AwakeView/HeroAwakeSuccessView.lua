--[[
    HeroAwakeSuc'ce's'sView
    英雄觉醒动画界面
]]

local HeroAwakeStateDialog = {
    [-1] = "683455", -- （未觉醒）
    [0]  = "683456", -- （觉醒完成）
    [1]  = "683457", -- （1阶完成）
    [2]  = "683458", -- （2阶完成）
}

local HERO_BG = {
    "BG_yingxiongpinzhibeiban_bai.png",
    "BG_yingxiongpinzhibeiban_cheng.png",
    "BG_yingxiongpinzhibeiban_lv.png",
    "BG_yingxiongpinzhibeiban_lan.png",
    "BG_yingxiongpinzhibeiban_zi.png",
    "BG_yingxiongpinzhibeiban_jin.png",
}

local HeroManager = require("game.hero.HeroManager")

local HeroAwakeSuccessView = class("HeroAwakeSuccessView", PopupBaseView)

function HeroAwakeSuccessView:create(heroId)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroTag_face")
    CCLoadSprite:call("loadDynamicResourceByName", "HeroAwake_face")

    local view = HeroAwakeSuccessView.new()
    Drequire("game.hero.Awaken.AwakeView.HeroAwakeSuccessView_ui"):create(view, 0)
    if view:initView(heroId) then
        return view
    end
end

function HeroAwakeSuccessView:initView(heroId)
    self.m_heroId = heroId
    local heroList = HeroManager:getHeroInfo()
    self.m_heroInfo = heroList and heroList[self.m_heroId]

    if not self.m_heroInfo then
        return false
    end

    self.m_awakeConfig = HeroManager.getHeroAwakeConfig(self.m_heroId, self.m_heroInfo.awakeLevel)
    if not self.m_awakeConfig then
        return false
    end

    self.ui.m_lvLabel_1:setString("Lv."..tostring(self.m_heroInfo.level))
    self.ui.m_successLabel:setString(getLang(HeroAwakeStateDialog[self.m_heroInfo.awakeLevel]))

    -- 设置头像
    self.ui.m_picNode_1:removeAllChildren()
    local spr = HeroManager.createHeroHeadAwake(self.m_heroId, self.m_heroInfo.awakeLevel)
    if spr then
        spr:setScale(1.2)
        self.ui.m_picNode_1:addChild(spr)
    end

    -- 设置背景
    local heroType = HeroManager.getHeroType(self.m_heroId)
    local frame = CCLoadSprite:call("getSF", HERO_BG[atoi(heroType) + 1])
    if frame then
        self.ui.m_cellBg_1:setSpriteFrame(frame)
    end

    -- 头像框
    local headFrame1 = HeroManager.getHeroAwakeHeadFrame(self.m_heroInfo.awakeLevel, 1)
    if headFrame1 then
        self.ui.m_frameRoot_1:setVisible(true)
        self.ui.m_headFrame_1:setSpriteFrame(CCLoadSprite:call("loadResource", headFrame1))
    else
        self.ui.m_frameRoot_1:setVisible(false)
    end
    
    return true
end

function HeroAwakeSuccessView:onEnter()

end

function HeroAwakeSuccessView:onExit()

end

function HeroAwakeSuccessView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return HeroAwakeSuccessView