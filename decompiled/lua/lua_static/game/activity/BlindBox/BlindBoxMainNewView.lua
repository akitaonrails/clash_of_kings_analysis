--盲盒活动 主界面
local BlindBoxMainNewView =
    class(
    "BlindBoxMainNewView",
    function()
        return PopupBaseView:create()
    end
)
local LOCAL_FIRST_ENTER = "BLIND_FIRST_ENTER"
function BlindBoxMainNewView:ctor()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    self.boxList = {}
end

function BlindBoxMainNewView:create(info)
    local view = BlindBoxMainNewView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView2")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView3")
    Drequire("game.activity.BlindBox.BlindBoxMainNewView_ui"):create(view, 1)
    if view:initNode(info) then
        return view
    end
end
function BlindBoxMainNewView:initNode(info)
    self.m_info = info
    self:setStyle(info)
    --创建盒子
    local y = 0
    local height = 0
    for i = 1, 9 do
        local boxCell = Drequire("game.activity.BlindBox.BlindBoxMainNewBoxCell"):create(i)
        boxCell:setStyle(info)
        boxCell:setAnchorPoint(0, 1)
       
        self.ui.m_nodeBox:addChild(boxCell)
		local size = boxCell:getSize()
        height = size.height
        local x = (i - 1) % 3 * size.width
        y = -math.floor((i - 1) / 3) * size.height
        boxCell:setPosition(ccp(x,y))
		table.insert(self.boxList,boxCell)
    end
    self.ui.m_nodeDi:setPositionY(y + self.ui.m_nodeBox:getPositionY() - 180 - height)
	--设置气泡
	self.ctrl:setQipao(self.ui.m_lbText,self.ui.m_qipaoSpr,getLang("9461741"))
    self:refreshUI()

    return true
end
function BlindBoxMainNewView:firstEnterPopAtlas()
    --第一次进入活动 展示图鉴
    local isFirst =  cc.UserDefault:getInstance():getBoolForKey(LOCAL_FIRST_ENTER..self.m_info.name, true) 
   
    if isFirst then
        cc.UserDefault:getInstance():setBoolForKey(LOCAL_FIRST_ENTER..self.m_info.name, false) 
        local view = self.ctrl:showAtlasNewView(self.m_info,nil,true)
        --几秒后消失
        local function removePOP()
            PopupViewController:call('removePopupView', view)
        end
        runTimeDelayFunc(view,removePOP,5)
    end
end

function BlindBoxMainNewView:refreshUI()
    self.m_info = self.ctrl:getViewDataByName(self.m_info.name)
	for i,boxCell in ipairs(self.boxList) do
		boxCell:refreshCell(self.m_info.boxData[i], i, self.m_info)
	end
    self.ui.m_nodeItem:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow({itemId = self.ctrl.costItemId,type = 0 }, self.ui.m_nodeItem, 50, nil, nil, nil, true)
    self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self:refreshTicketNum()
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.ctrl.costItemId, "icon")
    self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("getSF",  pic..".png") )
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 50, true)
    self.ui.m_lbItem:setString("x"..self.m_info.costAll)
    self:firstEnterPopAtlas()
end
function BlindBoxMainNewView:refreshTicketNum()
    --道具数量
    local num = getToolCount(self.ctrl.costItemId)
    self.ui.m_lbNum:setString(num)
end
---活动倒计时
function BlindBoxMainNewView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end
function BlindBoxMainNewView:onPreviewClick()
    local MAX_RATE = 1000000 --服务器用特殊款
    local params = {}
    params.title = getLang('101553')
    params.rwdData = {}

    local function getReward(id)
        local reward = GlobalData:call("getCachedRewardData", id)
        local rewardData = arrayToLuaTable(reward)
        return rewardData[1]
    end
    for i,v in ipairs(self.m_info.specialPool) do
        local info = getReward(v.rewardId)
        info.value.rate = 100 * v.power / MAX_RATE
        table.insert( params.rwdData,info)
        self.specialPower = info.value.rate
    end
    local commonTotal = 0
    for i,v in ipairs(self.m_info.commonPool) do
        commonTotal = commonTotal + v.power
    end
    for i,v in ipairs(self.m_info.commonPool) do
        local info = getReward(v.rewardId)
        info.value.rate =  (100 -  self.specialPower )* v.power / commonTotal
        table.insert( params.rwdData,info)
    end
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create({params})
    PopupViewController:addPopupView(view)
end

function BlindBoxMainNewView:onEnter()
    self.ui.m_titleTxt:setString(self.ctrl:getCellName(self.m_info.name))
    registerScriptObserver(self, self.refreshUI, "BlindBox_refresh_new")
	--活动倒计时
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
			end, 1, false))
	  self:updateTime(0)
    registerScriptObserver(self, self.refreshTicketNum, PAYMENT_COMMAND_RETURN)
end
function BlindBoxMainNewView:onExit()
    unregisterScriptObserver(self, "BlindBox_refresh_new")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end
function BlindBoxMainNewView:onClickAllOpen()
    
   if not self.ctrl:isItemEnough(self.m_info.costAll) then return end
    
    self.ui.m_btnOpen:setEnabled(false)
    self.ctrl:reqOpenByGroupId(self.m_info.groupId, BOX_OPEN_TYPE.ALL,nil,function (tbl)
        self.ui.m_btnOpen:setEnabled(true)
        local view = Drequire("game.activity.BlindBox.BlindBoxResultNewView"):create(self.m_info, BOX_OPEN_TYPE.ALL ,tbl)
        PopupViewController:addPopupView(view)
    end)
end
function BlindBoxMainNewView:onClickRank()
    local view = Drequire("game.activity.BlindBox.BlindBoxRankView"):create()
    PopupViewController:addPopupInView(view)
end
function BlindBoxMainNewView:onClickAtlas()
    self.ctrl:showAtlasNewView(self.m_info)
end
function BlindBoxMainNewView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461739"))
    PopupViewController:addPopupView(view)
end
function BlindBoxMainNewView:onClickAddTicket()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.ctrl.costItemId)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function BlindBoxMainNewView:setStyle(info)
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_bg_"..info.name..".png")
	if not frame  then
        self.ui.m_spBg:setVisible(false)
		for i=1,2 do
			self.ui["m_spOldBg"..i]:setVisible(true)
		end
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_bg_"..info.name..".png"))
    self.ui.m_spBigIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_icon_"..info.name..".png"))
    self.ui.m_spFanyan:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_fanyan_"..info.name..".png"))
	for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..info.name..".png"))
	end
	self.ui.m_spDizuo1:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_dizuo_"..info.name..".png"))
    self.ui.m_spDizuo2:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_dizuo_"..info.name..".png"))
	for i=1,4 do
		self.ui["m_spPointLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_point_light_"..info.name..".png"))
	end
end
return BlindBoxMainNewView
