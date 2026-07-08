--[[
    TiandaoBoxInfoView
    预览勤劳宝箱
]]
local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")

local TiandaoBoxInfoView = class("TiandaoBoxInfoView", PopupBaseView)

function TiandaoBoxInfoView:create(box_id)
    local view = TiandaoBoxInfoView.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoView_ui"):create(view)
    if view:initView(box_id) then
        return view
    end

    return nil
end

function TiandaoBoxInfoView:initView(box_id)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
    CCLoadSprite:call("loadDynamicResourceByName", "goods_03")

    self.m_box_id = box_id
    self.ui.m_randLabel:setString(getLang("10200028")) -- 10200028=将随机获得以下一项物品
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okButton, getLang("101189")) -- 101189=我知道了

    self.ui.m_boxIcon:removeAllChildren()
    self.ui.m_boxHaloBg:removeAllChildren()
    -- 36002121 励精图治宝箱   36002150 勤政宝箱
    if self.m_box_id == "36002121" then
        self.ui.m_titleLabel:setString(getLang("10200013")) -- 10200013=励精图治宝箱  10200017=勤政宝箱
        local icon_name = "lijingtuzhi_box.png"
        self.ui.m_boxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon_name))
        self:makeParticle()
    elseif self.m_box_id == "36002150" then
        self.ui.m_titleLabel:setString(getLang("10200017")) -- 10200013=励精图治宝箱  10200017=勤政宝箱
        local icon_name = "qinzheng_box.png"
        self.ui.m_boxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon_name))
    else
        -- error
        dump("---- TiandaoBoxInfoView:initView box_id error")
        return
    end

    self:initRewardList()

    -- 添加列表
	local delegate = {}
	delegate.gridAtIndex              = function(tab, idx)  return self:gridAtIndex(tab, idx)           end
    delegate.numberOfCellsInTableView = function(tab)       return self:numberOfCellsInTableView(tab)   end
    delegate.numberOfGridsInCell      = function(tab)       return self:numberOfGridsInCell(tab)        end
    delegate.gridSizeForTable         = function(tab, idx)  return self:cellSizeForTable(tab, idx)      end

    local list_size  = self.ui.m_listNode:getContentSize()
    -- dump(list_size, "-----list_size")
	self.m_tableViewTask = require("game.utility.TableViewMultiCol").new(CCSize(list_size.width,list_size.height))
	self.m_tableViewTask:setDelegate(delegate)
	self.m_tableViewTask:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableViewTask:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.m_tableViewTask:setSwallowsTouches(true)
	self.ui.m_listNode:addChild(self.m_tableViewTask)
	self.m_tableViewTask:setPosition(cc.p(0, 0))
    self.m_tableViewTask:setAnchorPoint(cc.p(0, 0))
    self.m_tableViewTask:reloadData()
    return true
end

function TiandaoBoxInfoView:onEnter()

end

function TiandaoBoxInfoView:onExit()

end

function TiandaoBoxInfoView:initRewardList(payed)
    self.m_rewards = {}
    local cfg  = CCCommonUtilsForLua:getPropById(self.m_box_id, "para1")
    self.m_rewards = string.split(cfg, "|")
    -- dump(self.m_rewards, "self.m_rewards")
end

function TiandaoBoxInfoView:gridAtIndex(tab, idx)
    idx = idx + 1
    if idx > #self.m_rewards then
        return nil
    end

    local reward = self.m_rewards[idx]

	local grid = tab:dequeueGrid()
	if grid ~= nil then
		grid:setData(reward, idx)
	 else
	 	grid = Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxInfoCell"):create(reward, idx)
	 end

	return grid
end

function TiandaoBoxInfoView:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_rewards/5)
end

function TiandaoBoxInfoView:numberOfGridsInCell( tab )
    return 5
end

function TiandaoBoxInfoView:cellSizeForTable(tab, idx)
    return 110, 110
end

function TiandaoBoxInfoView:makeParticle()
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

function TiandaoBoxInfoView:onClickBtnRateInfo()
    local reward_info  = CCCommonUtilsForLua:getPropById(self.m_box_id, "reward_info")
    self:openGoodsRewardListView(reward_info)
end

function TiandaoBoxInfoView:openGoodsRewardListView(reward_info)
	local rewardVec = string.split(reward_info, "|")
	local rewardId = rewardVec[1]
	local rwd = GlobalData:call("getCachedRewardData", rewardId)
    local rwdData = arrayToLuaTable(rwd)

    if #rwdData == 0 then
	    GlobalData:call("checkAndRequestRewardData", rewardId)
    end
    local titleName
    if #rewardVec < 2 then  
	    titleName = getLang("9200246")
	else
		if tonumber(rewardVec[2]) == 0 then 
			titleName = getLang("9200246")
    	else 
    		titleName = getLang("9200247")
    	end
    end
	local view = Drequire("commonView.RewardListShowView"):create({rewardId = rewardId, reward = rwdData, btnName = getLang("101274"), titleName = titleName, rewardInfo = rewardVec})
	PopupViewController:addPopupView(view)
end

function TiandaoBoxInfoView:onOKButtonClick()
    PopupViewController:call("removePopupView", self)
end

function TiandaoBoxInfoView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return TiandaoBoxInfoView