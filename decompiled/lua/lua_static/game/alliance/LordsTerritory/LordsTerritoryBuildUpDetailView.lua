-- 建筑重装升级详情界面
local LordsTerritoryBuildUpDetailView = class("LordsTerritoryBuildUpDetailView",
    function()
        return PopupBaseView:create()
    end
)
LordsTerritoryBuildUpDetailView.__index = LordsTerritoryBuildUpDetailView

function LordsTerritoryBuildUpDetailView:create(params)
    local view = LordsTerritoryBuildUpDetailView.new()
    view:registerObserver()
    Drequire("game.alliance.LordsTerritory.LordsTerritoryBuildUpDetailView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function LordsTerritoryBuildUpDetailView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    CCLoadSprite:call("doResourceByCommonIndex", 208, true)
    self.ltCtrl = require("game.alliance.LordsTerritory.LordsTerritoryController").getInstance()
    self.m_data = params
    self:setView()
    return true
end

function LordsTerritoryBuildUpDetailView:setView()
    local sficon = CCLoadSprite:call("getSF", self.m_data.icon .. ".png")
	if sficon then
		self.ui.m_sprIcon:setSpriteFrame(sficon)
    end
    self.ui.m_lblSkill:setString(getLang(self.m_data.des_text))
    local titleString = string.format("%sLv%s", getLang(self.m_data.name), self.m_data.level)
    self.ui.m_titleLabel:setString(titleString)
	if self.m_data.next_level == "-1" then -- 未达到最高等级
        self.ui.m_btnUp:setEnabled(false)
        self.ui.m_progressNode2:setVisible(false)
        self.ui.m_lblLvMax:setVisible(true)
        self.ui.m_lblLvMax:setString(getLang("624543"))
	end
   
    local nowEffectNum = self.ltCtrl:getEffectNumByLevel(self.m_data.lvpropadd, tonumber(self.m_data.level))
    local nextEffectNum = self.ltCtrl:getEffectNumByLevel(self.m_data.lvpropadd, tonumber(self.m_data.next_level))
    if self.m_data.show == "0" then
        nowEffectNum = nowEffectNum .. "%"
        nextEffectNum = nextEffectNum .. "%"
    end
    self.ui.m_lblNowProcess:setString(string.format("%s:%s", getLang("105455"), nowEffectNum))
    self.ui.m_lblNextProcess:setString(string.format("%s:%s", getLang("105456"), nextEffectNum))
    local maxLevel = self.ltCtrl:getMaxLevel(self.m_data.lvpower)
    self.ui.m_spLvProcess:setScaleX(math.max(0, math.min(1, tonumber(self.m_data.level)/maxLevel)))
    self.ui.m_lblLvProcess:setString(string.format("%s/%d", self.m_data.level, maxLevel))
    local addPower = self.ltCtrl:getPerLevelUpAddPower(self.m_data.lvpower, tonumber(self.m_data.next_level))
    local addPowerStr = "<s 18><c b8ac84ff>" .. getLang("624542") .. ":<c fa965dff>" .. addPower
    self:setAddPowerTxt(addPowerStr, self.ui.m_lblPower1)
    self.ui.m_lblUpTime:setString(CC_SECTOA(tonumber(self.m_data.needMills)/1000))

    self:setNeedConditionView()
end

function LordsTerritoryBuildUpDetailView:setAddPowerTxt(str, lbl)
    local text = IFHyperlinkText:call("create",str,cc.size(400,0),false,false)
	text:setAnchorPoint(cc.p(0, 0.5))
	text:setPosition(lbl:getPosition())
	self.ui.m_nodeSkill:addChild(text)
end

function LordsTerritoryBuildUpDetailView:setNeedConditionView()
    local need_arr = {}
    -- 建筑等级
    if self.m_data.building_need then
        for i=1, #self.m_data.building_need do
            local per_data = {cellType=2,  buildData=self.m_data.building_need[i]}
            table.insert(need_arr, #need_arr+1, per_data)
        end
    end

    -- 前置科技
    if self.m_data.condition then
        local conditionArr = string.split(self.m_data.condition, "|")
        for i=1, #conditionArr do
            local con_data = self.ltCtrl:getConditionData(conditionArr[i])
            if not table.isNilOrEmpty(con_data) then
                local per_data = {cellType=3,  conData=con_data}
                table.insert(need_arr, #need_arr+1, per_data)
            end
        end
    end

    -- 道具
    if self.m_data.item_need then
        local itemArr = string.split(self.m_data.item_need, "|")
        for i=1, #itemArr do
            local arr_i = string.split(itemArr[i], ";")
            local per_data = {cellType=1, itemId=arr_i[1], itemNum=tonumber(arr_i[2])}
            table.insert(need_arr, #need_arr+1, per_data)
        end
    end

    -- 资源
    if self.m_data.resource_need then
        local resArr = string.split(self.m_data.resource_need, "|")
        for i=1, #resArr do
            local arr_i = string.split(resArr[i], ";")
            local per_data = {cellType=0, itemId=arr_i[1], itemNum=tonumber(arr_i[2])}
            table.insert(need_arr, #need_arr+1, per_data)
        end
    end

    self.ui:setTableViewDataSource("m_listTableView", need_arr)
end

function LordsTerritoryBuildUpDetailView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function LordsTerritoryBuildUpDetailView:onTouchMoved(x, y)
end

function LordsTerritoryBuildUpDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function LordsTerritoryBuildUpDetailView:changeUpBtn()
	self.ui.m_btnUp:setEnabled(false)
end

function LordsTerritoryBuildUpDetailView:onEnter()
    
end

function LordsTerritoryBuildUpDetailView:registerObserver()
    local function callback(params) self:changeUpBtn() end
	local handler = self:registerHandler(callback)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MsgLordsTerritoryRefreshNotSatisfied")
end

function LordsTerritoryBuildUpDetailView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgLordsTerritoryRefreshNotSatisfied")
end

function LordsTerritoryBuildUpDetailView:onClickUpBtn()
    self.ltCtrl:requestBuildingUp(tonumber(self.m_data.group))
    self:onCloseButtonClick()
end

function LordsTerritoryBuildUpDetailView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

return LordsTerritoryBuildUpDetailView
