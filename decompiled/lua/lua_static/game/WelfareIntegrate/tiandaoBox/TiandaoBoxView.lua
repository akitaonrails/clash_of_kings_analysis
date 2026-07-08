--[[
    TiandaoBoxView
    勤劳宝箱Layer
]]

local TIANDAO_VIEW_CLICK_DESC = "TiandaoBoxViewClickDesc"       -- 活动详情点击次数
local TIANDAO_VIEW_CLICK_UPGRADE = "TiandaoBoxViewClickUpgrade" -- 升级宝箱点击次数
local TIANDAO_VIEW_CLICK_PREVIEW = "TiandaoBoxViewClickPreview" -- 宝箱预览的点击次数
local TIANDAO_VIEW_CLICK_BOX_IMG = "TiandaoBoxViewClickBoxImg"  -- 宝箱图片预览的点击次数

local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")

local TiandaoBoxView = class("TiandaoBoxView", cc.Layer, utils.getAutoManageClass())

function TiandaoBoxView:create(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "TiandaoBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "godGift_face")
    local view = TiandaoBoxView.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize) then
        return view
    end
    return false
end

function TiandaoBoxView:initView(viewSize)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_upgradeBoxBtn, getLang("10200022")) -- 10200022=升级宝箱
    -- 10200021=每日0时，宝箱奖励将通过邮件发放
    self.ui.m_desc2:setString(getLang("10200021"))
    self.ui.m_desc3:setString(getLang("10200045")) -- 10200045=结算中
    self.m_cfg_data = CCCommonUtilsForLua:getGroupByKey("god_treasure_tiandao")
    return true
end

function TiandaoBoxView:onEnter()
    self:updateView()
    registerScriptObserver(self, self.updateView, MessageType.MSG_TIANDAO_BOX_VIEW_TASK)
    TiandaoBoxController.getInstance():sendGetViewCmd()
end

function TiandaoBoxView:updateView()
    local open = CCCommonUtilsForLua:isFunOpenByKey("god_treasure_bow")
    local canBuy =  open and TiandaoBoxController.getInstance().m_canBuy
    self:setUIVisible(canBuy)
    if not canBuy then
        return
    end

    -- 勤政 "qinzheng_box.png" or 励精图治 "lijingtuzhi_box.png"
    self.ui.m_titleLabel:setString(getLang("10200043")) -- 10200043=励精图治
    local count = TiandaoBoxController.getInstance().m_itemNum or "0"
    self.ui.m_boxCount:setString("x"..count)
    self.ui.m_boxCount:runAction(cc.Sequence:create(cc.ScaleTo:create(0.2, 2), cc.ScaleTo:create(0.1, 1)))
    local payed = TiandaoBoxController.getInstance().m_payed
    local icon_name = payed and "lijingtuzhi_box.png" or "qinzheng_box.png"
    self.ui.m_boxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon_name))
    self.ui.m_upgradeBoxBtn:setVisible(not payed)

    -- 10200019=可升级至励精图治宝箱获得更多丰厚奖励
    -- 10200065=物华天宝，希世之珍
    -- self.ui.m_descLabel:setString(getLang("10200019").."\n"..getLang("10200021"))
    self.ui.m_desc1:setString(payed and getLang("10200065") or getLang("10200019"))
    self.ui.m_desc1:setTextColor(payed and cc.c4b(255,215,0,255) or cc.WHITE)

    self:updateTaskList()

    if payed then
        self:makeParticle()
    else
        self.ui.m_boxIcon:removeAllChildren()
        self.ui.m_boxHaloBg:removeAllChildren()
    end
end

function TiandaoBoxView:setUIVisible(canBuy)
    self.ui.m_btnInfo:setVisible(canBuy)
    self.ui.m_desc3:setVisible(not canBuy) --结算中
    self.ui.m_boxNode:setVisible(canBuy)
    self.ui.m_tableView:setVisible(canBuy)
end

function TiandaoBoxView:updateTaskList()
    local data = TiandaoBoxController.getInstance():getMissions()
    local task_list = {}
    for key, value in pairs(self.m_cfg_data) do
        local mission = data[key]
        if mission ~= nil then
            value["status"] = tonumber(mission["status"])
            value["value"]  = mission["value"]
            value["needTimes"] = mission["needTimes"]
            value["index"]  = tonumber(value["index"])
            table.insert(task_list, value)
        end
    end
    table.sort(task_list, function (task1, task2)
        return task1.index < task2.index
    end)
    -- dump(task_list, "task_list")
    self.ui:setTableViewDataSource("m_tableView", task_list)
end

function TiandaoBoxView:onUpgradeButtonClick()
    -- 新增打点 升级宝箱点击次数
    local open = CCCommonUtilsForLua:isFunOpenByKey("god_treasure_bow")
    local canBuy =  open and TiandaoBoxController.getInstance().m_canBuy
    if canBuy then
        local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxUpgradeView"):create()
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function TiandaoBoxView:onClickBtnInfo()
    -- 新增打点 点击宝箱预览的点击次数
    local payed = TiandaoBoxController.getInstance().m_payed
    local box_id = payed and "36002121" or "36002150" -- 36002121 励精图治宝箱   36002150 勤政宝箱
    local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoView"):create(box_id)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TiandaoBoxView:makeParticle()
    self.ui.m_boxIcon:removeAllChildren()
    self.ui.m_boxHaloBg:removeAllChildren()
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
			self.ui.m_boxIcon:addChild(particle)
		end
    end

	for i, v in ipairs(bgParticle) do
		local plistPath = rootPath .. v[1]
		local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
			particle:setPosition(unpack(v[2]))
			-- particle:setContentSize(999999,9999999)
			self.ui.m_boxHaloBg:addChild(particle)
		end
    end
end

function TiandaoBoxView:onClickBtnDesc()
    -- local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxDescView"):create()
    -- 新增打点 活动详情点击次数
    -- 改成通用对话框
    local params = {}
    params.title = getLang("165832") -- 165832=详情
    params.info = getLang("10200064") -- 10200064=活动规则：\n1.活动持续3天，完成每天对应的任务即可领取宝箱\n2.系统时间0时~1时，为结算时间\n3.宝箱必须领主亲自领取才会计入，次日结算后邮件发放宝箱奖励
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TiandaoBoxView:onClickBoxImage()
    -- 新增打点 点击宝箱预览的点击次数
    local payed = TiandaoBoxController.getInstance().m_payed
    local box_id = payed and "36002121" or "36002150" -- 36002121 励精图治宝箱   36002150 勤政宝箱
    local view = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoView"):create(box_id)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function TiandaoBoxView:onExit()
    unregisterScriptObserver(self, MessageType.MSG_TIANDAO_BOX_VIEW_TASK)
end


return TiandaoBoxView