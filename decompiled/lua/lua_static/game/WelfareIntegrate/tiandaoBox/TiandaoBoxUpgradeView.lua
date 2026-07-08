--[[
    TiandaoBoxUpgradeView
    天道宝箱升级
]]

local TIANDAO_UPGRADE_VIEW_CLICK_UP = "TiandaoBoxUpgradeViewClickUp"        -- 点击升级宝箱的点击次数
local TIANDAO_UPGRADE_VIEW_CLICK_INFO = "TiandaoBoxUpgradeViewClickInfo"    -- 升级宝箱界面点击次数

local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")

local TiandaoBoxUpgradeView = class("TiandaoBoxUpgradeView", PopupBaseView)

function TiandaoBoxUpgradeView:create()
    local view = TiandaoBoxUpgradeView.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxUpgradeView_ui"):create(view)
    if view:initView() then
        return view
    end
    return nil
end

function TiandaoBoxUpgradeView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

    local info_list = LiBaoController.getInstance():getCurLiBaoMapInLua("267")
    if #info_list <= 0 then
        return false
    end

    -- 设置货币价格
    local info = info_list[1]
    self.ui.m_titleTxt:setString(getLang("10200022")) -- 10200022=升级宝箱
    local money = LuaController:call("getDollarString", info.dollar, info.product_id)
    self.ui.m_moneyLabel:setString(money)
    self.ui.m_updateLabel:setString(getLang("10200022")) -- 10200022=升级宝箱

    self.ui.m_leftBoxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "qinzheng_box.png"))
    self.ui.m_leftBoxName:setString(getLang("10200017")) -- 10200017=勤政宝箱
    self.ui.m_leftBoxReward:setString(getLang("10200023")) -- 10200023=部分随机奖励预览

    self.ui.m_rightBoxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "lijingtuzhi_box.png"))
    self.ui.m_rightBoxName:setString(getLang("10200013")) -- 10200013=励精图治宝箱 
    self.ui.m_rightBoxReward:setString(getLang("10200023")) -- 10200023=部分随机奖励预览

    local left_cfg  = CCCommonUtilsForLua:getPropById("36002150", "para1") -- 210090|214121|209861
    local left_reward = string.split(left_cfg, "|")
    for index, value in ipairs(left_reward) do
        if index > 3 then
            break
        end

        local node = self.ui["m_leftReward"..index]
        node:removeAllChildren()
        LibaoCommonFunc.createDataItemTouchNode({
            itemData = {
                type = 0,
                itemId = value,
                -- num = 1
            },
            iconNode = node,
            iconSize = 80,
            numLabel = nil,
            -- beTouch = true,   默认可以触摸
            -- touchParentNode = self.ui.m_iconBg,
        })
    end

    local right_cfg = CCCommonUtilsForLua:getPropById("36002121", "para1")
    local right_reward = string.split(right_cfg, "|")
    for index, value in ipairs(right_reward) do
        if index > 3 then
            break
        end
        
        local node = self.ui["m_rightReward"..index]
        node:removeAllChildren()
        LibaoCommonFunc.createDataItemTouchNode({
            itemData = {
                type = 0,
                itemId = value,
                -- num = 1
            },
            iconNode = node,
            iconSize = 80,
            numLabel = nil,
            -- beTouch = true,   默认可以触摸
            -- touchParentNode = self.ui.m_iconBg,
        })
    end

    -- 10200070=1、可将当日所有勤政宝箱升级至励精图治宝箱。（包含还未获得的）\n2、励精图治宝箱包含更多丰富奖励，详情可查看“宝箱详情”
    self.ui.m_upgradeDesc:setString(getLang("10200070"))
    return true
end

function TiandaoBoxUpgradeView:onEnter()
    registerScriptObserver(self, self.playEffect, MessageType.MSG_TIANDAO_BOX_UPGRADE_VIEW)
end

function TiandaoBoxUpgradeView:onExit()
    unregisterScriptObserver(self, MessageType.MSG_TIANDAO_BOX_UPGRADE_VIEW)
end

function TiandaoBoxUpgradeView:playEffect()
    -- local toPos = cc.p(-self.ui.m_boxBg:getPositionX(), self.ui.m_boxBg:getPositionY())
    -- self.ui.m_boxBg:runAction(cc.MoveTo:create(0.4, toPos))
    local payed = TiandaoBoxController.getInstance().m_payed
    if payed then
        self:makeParticle()
    else
        self.ui.m_boxIcon:removeAllChildren()
        self.ui.m_boxHaloBg:removeAllChildren()
    end
end

function TiandaoBoxUpgradeView:onUpgradeButtonClick()
    -- 新增打点 点击升级宝箱的点击次数
    self.ui.m_upgradeBtn:setEnabled(false)
    local open = CCCommonUtilsForLua:isFunOpenByKey("god_treasure_bow")
    local canBuy =  open and TiandaoBoxController.getInstance().m_canBuy
    if canBuy then
        LiBaoController.getInstance():callPayment("764557") --购买礼包
    end
end

function TiandaoBoxUpgradeView:makeParticle(box_icon, halo_bg)
    self.ui.m_rightBoxIcon:removeAllChildren()
    self.ui.m_rightBoxHaloBg:removeAllChildren()
    local bgParticle = {
        {"baoxiang1.plist", {223,32}},
        {"baoxiang2.plist", {223,32}},
    }

	local boxParticle = {
		{"baoxiang3.plist", {135,88}},
		{"baoxiang4.plist", {129,103}},
		{"baoxiang5.plist", {129,103}},
        {"baoxiang6.plist", {129,120}},
        {"baoxiang7.plist", {129,150}},
    }
    
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	for i, v in ipairs(boxParticle) do
		local plistPath = rootPath .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
			particle:setPosition(unpack(v[2]))
			-- particle:setContentSize(999999,9999999)
			self.ui.m_rightBoxIcon:addChild(particle)
		end
    end

	for i, v in ipairs(bgParticle) do
		local plistPath = rootPath .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
			particle:setPosition(unpack(v[2]))
			-- particle:setContentSize(999999,9999999)
			self.ui.m_rightBoxHaloBg:addChild(particle)
		end
    end
end

function TiandaoBoxUpgradeView:onClickBtnInfo()
    -- 新增打点 升级宝箱界面点击次数
    -- 36002121 励精图治宝箱   36002150 勤政宝箱
    local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoView"):create("36002121")
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TiandaoBoxUpgradeView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return TiandaoBoxUpgradeView