--盲盒活动 主界面
local BlindBoxMainView =
    class(
    "BlindBoxMainView",
    function()
        return PopupBaseView:create()
    end
)
local LOCAL_FIRST_ENTER = "BLIND_FIRST_ENTER"
function BlindBoxMainView:ctor()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    self.boxList = {}
end

function BlindBoxMainView:create()
    local view = BlindBoxMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView2")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView3")
    Drequire("game.activity.BlindBox.BlindBoxMainView_ui"):create(view, 1)
    if view:initNode() then
        return view
    end
end

function BlindBoxMainView:initNode()
    --创建盒子
   for i = 1, 9 do
        local boxCell = nil
        if self.m_theme then
            boxCell = Drequire("game.activity.BlindBox.BlindBoxMainNewBoxCell"):create(i)
            boxCell:setStyle({name=self.m_theme})
        else
            boxCell = Drequire("game.activity.BlindBox.BlindBoxMainBoxCell"):create(i)
        end
        boxCell:setAnchorPoint(0, 1)
       
        self.ui.m_nodeBox:addChild(boxCell)
		local size = boxCell:getSize()
        local x = (i - 1) % 3 * size.width
        local y = -math.floor((i - 1) / 3) * size.height
        boxCell:setPosition(ccp(x,y))
		table.insert(self.boxList,boxCell)
    end
	--设置气泡
	self.ctrl:setQipao(self.ui.m_lbText,self.ui.m_qipaoSpr,getLang("9461741"))
    self.ctrl:reqData()

   
    return true
end
function BlindBoxMainView:firstEnterPopAtlas()
    --第一次进入活动 展示图鉴
    local isFirst =  cc.UserDefault:getInstance():getBoolForKey(LOCAL_FIRST_ENTER, true) 
   
    if isFirst then
        cc.UserDefault:getInstance():setBoolForKey(LOCAL_FIRST_ENTER, false) 
        local view = nil
        if self.m_theme then
            view = self.ctrl:showAtlasViewTheme(self.m_theme)
        else
            view = self.ctrl:showAtlasView()
        end
        --几秒后消失
        local function removePOP()
            PopupViewController:call('removePopupView', view)
        end
        runTimeDelayFunc(view,removePOP,5)
    end
end

function BlindBoxMainView:refreshUI()
	for i,boxCell in ipairs(self.boxList) do
		boxCell:refreshCell(self.ctrl.boxData[i], i)
	end
    self.ui.m_nodeItem:removeAllChildren()
    LibaoCommonFunc.createItemInfoShow({itemId = self.ctrl.costItemId,type = 0 }, self.ui.m_nodeItem, 50, nil, nil, nil, true)
    self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self:refreshTicketNum()
    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", self.ctrl.costItemId, "icon")
    self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("getSF",  pic..".png") )
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 50, true)
    self.ui.m_lbItem:setString("x"..self.ctrl.costAll)
    self:firstEnterPopAtlas()
end
function BlindBoxMainView:refreshTicketNum()
    --道具数量
    local num = getToolCount(self.ctrl.costItemId)
    self.ui.m_lbNum:setString(num)
end
---活动倒计时
function BlindBoxMainView:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end
function BlindBoxMainView:onPreviewClick()
    local MAX_RATE = 1000000 --服务器用特殊款
    local params = {}
    params.title = getLang('101553')
    params.rwdData = {}

    local function getReward(id)
        local reward = GlobalData:call("getCachedRewardData", id)
        local rewardData = arrayToLuaTable(reward)
        return rewardData[1]
    end
    for i,v in ipairs(self.ctrl.specialPool) do
        local info = getReward(v.rewardId)
        info.value.rate = 100 * v.power / MAX_RATE
        table.insert( params.rwdData,info)
        self.specialPower = info.value.rate
    end
    local commonTotal = 0
    for i,v in ipairs(self.ctrl.commonPool) do
        commonTotal = commonTotal + v.power
    end
    for i,v in ipairs(self.ctrl.commonPool) do
        local info = getReward(v.rewardId)
        info.value.rate =  (100 -  self.specialPower )* v.power / commonTotal
        table.insert( params.rwdData,info)
    end
    local view = Drequire("game.CommonPopup.commonMultiLevelRate.commonMultiLevelRateView"):create({params})
    PopupViewController:addPopupView(view)
end

function BlindBoxMainView:onEnter()
    self.ui.m_titleTxt:setString(getLang("9461735"))
    registerScriptObserver(self, self.refreshUI, "BlindBox_refresh")
	--活动倒计时
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
			end, 1, false))
	  self:updateTime(0)
    registerScriptObserver(self, self.refreshTicketNum, PAYMENT_COMMAND_RETURN)
end
function BlindBoxMainView:onExit()
    unregisterScriptObserver(self, "BlindBox_refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
	if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
end
function BlindBoxMainView:onClickAllOpen()
    
   if not self.ctrl:isItemEnough(self.ctrl.costAll) then return end
    
    self.ui.m_btnOpen:setEnabled(false)
    self.ctrl:reqOpen(BOX_OPEN_TYPE.ALL,nil,function (tbl)
        self.ui.m_btnOpen:setEnabled(true)
        if self.m_theme then
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):createWithTheme(self.m_theme, BOX_OPEN_TYPE.ALL,tbl )
        else
            view = Drequire("game.activity.BlindBox.BlindBoxResultView"):create(BOX_OPEN_TYPE.ALL,tbl )
        end
        PopupViewController:addPopupView(view)
    end)
end
function BlindBoxMainView:onClickRank()
    local view = nil
    if self.m_theme then
        view = Drequire("game.activity.BlindBox.BlindBoxRankView"):createWithTheme(self.m_theme)
    else
        view = Drequire("game.activity.BlindBox.BlindBoxRankView"):create()
    end
    PopupViewController:addPopupInView(view)
end
function BlindBoxMainView:onClickAtlas()
    if self.m_theme then
        self.ctrl:showAtlasViewTheme(self.m_theme)
    else
        self.ctrl:showAtlasView()
    end
end
function BlindBoxMainView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("9461739"))
    PopupViewController:addPopupView(view)
end
function BlindBoxMainView:onClickAddTicket()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.ctrl.costItemId)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function BlindBoxMainView:createWithTheme(theme)
    local view = BlindBoxMainView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView2")
    CCLoadSprite:call("loadDynamicResourceByName", "BlindBox_newView3")
    Drequire("game.activity.BlindBox.BlindBoxMainNewView_ui"):create(view, 1)
    if view:initNodeWithTheme(theme) then
        return view
    end
end
function BlindBoxMainView:initNodeWithTheme(theme)
    self.m_theme = theme
    self:setStyle(theme)
    self:initNode()
    return true
end
function BlindBoxMainView:setStyle(theme)
    self.ui.m_btnRank:setVisible(true)
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_bg_"..theme..".png")
	if not frame  then
        self.ui.m_spBg:setVisible(false)
		for i=1,2 do
			self.ui["m_spOldBg"..i]:setVisible(true)
		end
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_bg_"..theme..".png"))
    self.ui.m_spBigIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_icon_"..theme..".png"))
    self.ui.m_spFanyan:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_fanyan_"..theme..".png"))
	for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..theme..".png"))
	end
	self.ui.m_spDizuo1:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_dizuo_"..theme..".png"))
    self.ui.m_spDizuo2:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_dizuo_"..theme..".png"))
	for i=1,4 do
		self.ui["m_spPointLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_point_light_"..theme..".png"))
	end
end

return BlindBoxMainView
