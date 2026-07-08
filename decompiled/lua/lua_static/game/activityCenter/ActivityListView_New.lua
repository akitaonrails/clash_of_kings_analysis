local ActivityListView_New = class("ActivityListView_New",
    function()
        return PopupBaseView:create()
    end
)
ActivityListView_New.__index = ActivityListView_New


local ActivityAdCell = class("ActivityAdCell",
    function()
        return CCTableViewCell:new()
    end
)
ActivityAdCell.__index = ActivityAdCell
local pointDistance = 30
local changeAdDeltTime = 3
local changeAdAllTime = 12
local pointSprTag = 999
-------------------------ActivityAdCell Start-------------------------
function ActivityAdCell:create(actId)
    local obj = ActivityController:call("getInstance"):call("getActObj", actId)
    if obj then
        self.pic = nil
        local sf = obj:getAdFrame()
        if (sf) then
            self.pic = cc.Sprite:createWithSpriteFrame(sf)
        else
            self.pic = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
        end
        local anchorY = CCCommonUtilsForLua:getPropById( actId , "anchorY_ad")
        if anchorY == "" then
            anchorY = 0 
        end
        anchorY = math.max(math.min(1 , anchorY) , 0)
        self.pic:setPosition(0, 0)
        self.pic:setAnchorPoint(ccp(0, anchorY))
        self:setContentSize(cc.size(640, 236))
        if (CCCommonUtilsForLua:isIosAndroidPad()) then
            self.pic:setScale(1)
        end    
        self:addChild(self.pic)
        self:refresh(actId)
        return self
    else
        return nil
    end
end

function ActivityAdCell:refresh(actId)
    local sf = ActivityController:call("getInstance"):call("getActObj", actId):getAdFrame()
    self.pic:setSpriteFrame(sf)
    local anchorY = CCCommonUtilsForLua:getPropById( actId , "anchorY_ad")
    if anchorY == "" then
        anchorY = 0 
    end
    anchorY = math.max(math.min(1 , anchorY) , 0)
    self.pic:setPosition(0, 0)
    self.pic:setAnchorPoint(ccp(0, anchorY))
    self:setContentSize(cc.size(640, 236))
end
-------------------------ActivityAdCell End-------------------------


local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")
function ActivityListView_New:create()
	local view = ActivityListView_New.new()
	Drequire("game.activityCenter.ActivityListView_New_ui"):create(view, 1)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ActivityListView_New:initView()
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 506, true)
    CCLoadSprite:call("loadDynamicResourceByName", "activity_ad")
    CCLoadSprite:call("loadDynamicResourceByName", "activity_ad_2")
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchlayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_touchlayer:setTouchEnabled(true)
    self.ui.m_touchlayer:setSwallowsTouches(false)
    -- 数据
    self.m_data = ActivityController:call("getInstance"):call("getSortedActivityIds")
    self.m_data = arrayToLuaTable(self.m_data)
    if (not self.m_data) then
        return false
    end
    if #self.m_data == 0 then
        dump("error:no activity,请策划、后端查找问题，前端不用查了...!!!")
    end
    self.m_nowActivityTbl = {} -- 当前活动
    self.m_nextActivityTbl = {} -- 即将开始 

    -- 主城等级和荣耀等级
    local v_mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
    -- Dprint('ActivityListView_New:initView v_mainCityLv='..v_mainCityLv)

    for k,v in pairs(self.m_data) do
        local obj = ActivityController:call("getInstance"):call("getActObj", v)
        if obj then
            local v_isAdd = true
            local actId = obj:getProperty('id')
            if actId then
                local v_lvShow = CCCommonUtilsForLua:getPropByIdGroup('activity_panel', actId , "lv_show")
                local v_lvShowInt = tonumber(v_lvShow) or 0
                -- 当主城等级大于等于配置表里的lv_show时，才添加活动
                v_isAdd = tonumber(v_mainCityLv) >= v_lvShowInt
                -- Dprint('ActivityListView_New:initView v_lvShow='..v_lvShowInt..' v_isAdd='..tostring(v_isAdd)..'  name='..obj:getProperty('name'))
            end
            -- 活动57654受解锁控制系统控制
            if v_isAdd and actId == "57645" then
                local NA_Controller = require("game.NightArena.NA_Controller")
                if not NA_Controller:isUnlockConditionMet() then
                    v_isAdd = false
                end
            end
            if v_isAdd then
                local isSpeAct = DailyActivityManager.isSpecialActivity(v)
                local stageObj = obj:call("getCurActivityStageAndLeftTime")
                local case_cond = stageObj.curStage
                if (not isSpeAct) then
                    if (case_cond == ActivityStage.ActivityStage_Running) then
                        table.insert(self.m_nowActivityTbl , v)
                    else
                        table.insert(self.m_nextActivityTbl , v)
                    end
                end
            end
        end
    end
    DailyActivityManager.addSpecialActivities(self.m_nowActivityTbl)

    --推荐排序
    function sortByRecommend(a,b)

        -- 幸运回归 & 王者归来 排在前面
        if DailyActivityManager.isSpecialActivity(a) and not DailyActivityManager.isSpecialActivity(b) then
            return true
        elseif not DailyActivityManager.isSpecialActivity(a) and DailyActivityManager.isSpecialActivity(b) then
            return false
        end

        if a ~= b then
            local objA = ActivityController:call("getInstance"):call("getActObj", a)
            local objB = ActivityController:call("getInstance"):call("getActObj", b)
            if objA and objB then
                local recommendA = objA:getProperty("recommend")
                local recommendB = objB:getProperty("recommend")
                local endTimeA = objA:getProperty("endTime")
                local endTimeB = objB:getProperty("endTime")
                if (recommendA == 1 and recommendB == 1 ) or (recommendA == 0 and recommendB == 0 ) then
                    return endTimeA < endTimeB
                elseif recommendA == 1 and recommendB == 0 then
                    return true
                elseif recommendA == 0 and recommendB == 1 then
                    return false
                end
            end
        end
        return false
    end
    table.sort(self.m_nowActivityTbl,sortByRecommend)

    -- 获取活动的详细信息 请求后台
    ActivityController:call("getInstance"):call("getActivityDetailInfo")
    self:onTag1ButtonClick()
    self.ui.m_titleTxt:setString(getLang("133000"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag1Button, getLang("400000"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag2Button, getLang("400001"))
    self.m_startTouchPt = cc.p(0,0)
    self.m_changeAdTimeCount = changeAdAllTime

    return true
end

function ActivityListView_New:clickAdArea(  )
    -- 打开界面
    ActivityController.getInstance():shouActUIById(self.m_actId)
end

function ActivityListView_New:changeTableList( tbl )
    -- 广告图
     local function createFunc(index)
        return ActivityAdCell.new():create(tbl[index + 1])
    end

    local function refreshFunc(cell, index)
        cell:refresh(tbl[index + 1])
    end

    local function cellMoveEvent(cell, index)
        self:changeTabInfo(index + 1)
    end

    local function cellTouchedEvent(cell, index)
        self:clickAdArea()
    end

    self.m_tableViewList = require("game.utility.TableViewCircle").new({
        size = cc.size(640, 236),
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellTouchedEvent = cellTouchedEvent,
        cellNum     = #tbl,
        cellSize    = cc.size(640, 236),
    })
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(self.m_tableViewList)
end
function ActivityListView_New:changeTabInfo(tabIdx)
    self.m_idx = tabIdx
    if self.m_nowTag == 1 then
        self.m_actId = self.m_nowActivityTbl[self.m_idx]
    elseif self.m_nowTag == 2 then
        self.m_actId = self.m_nextActivityTbl[self.m_idx]
    end
    local obj = ActivityController:call("getInstance"):call("getActObj", self.m_actId)
    if obj then
        self.ui.m_desLabel:setString(obj:getProperty("name"))
        -- self.ui.m_desLabel:setString(obj:getProperty("name") .. ":" .. getLang(obj:getProperty("desc_info")))
        local pointSpr = self.ui.m_pointNode:getChildByTag(pointSprTag)
        if pointSpr then
            pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(self.m_idx):getPositionX())
        end
    end
    self:update(0)
end

function ActivityListView_New:onLeftButtonClick()
    if (self.m_tableViewList and self.m_idx) then
        local index = self.m_idx - 2
        --if index < 0 then index = #self.m_armyIds end
        self.m_tableViewList:getContainer():stopAllActions()
        self.m_tableViewList:moveNextCell(index, false)
    end
end

function ActivityListView_New:onRightButtonClick()
    if (self.m_tableViewList and self.m_idx) then
        local index = self.m_idx
        --if index > #self.m_armyIds then index = #self.m_armyIds end
        self.m_tableViewList:getContainer():stopAllActions()
        self.m_tableViewList:moveNextCell(index, false)
    end
end

function ActivityListView_New:addChangePointTag(  )
    self.ui.m_pointNode:removeAllChildren()
    local nowActNum = 0
    if self.m_nowTag == 1 then
        nowActNum = #self.m_nowActivityTbl
    elseif self.m_nowTag == 2 then
        nowActNum = #self.m_nextActivityTbl
    end
    local leftBeginPos = - nowActNum / 2 * pointDistance
    for i=1,nowActNum do
        local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
        self.ui.m_pointNode:addChild(pointBg)
        pointBg:setTag(i)
        pointBg:setPositionX(leftBeginPos + (i - 1) * pointDistance)
    end

    if nowActNum > 0 then
        local pointSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
        self.ui.m_pointNode:addChild(pointSpr)
        pointSpr:setTag(pointSprTag)
        pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(1):getPositionX())
    end
end

function ActivityListView_New:onGetDragonPlayoffDataCallBack(ref)
    local info = ref
    if (not info or info:objectForKey("errorCode")) then
        return
    end
    local dic = CCDictionary:create()
    local state = info:valueForKey("state"):intValue()
    local turns = info:valueForKey("turns"):intValue()
    if (state<2 or state>6) then 
        dic:setObject(CCString:create("DragonPlayoffView"), "name")
    else
        if (turns<4) then 
            dic:setObject(CCString:create("DragonPlayoffAgainstView"), "name")
        else
            dic:setObject(CCString:create("DragonPlayoffKnockView"), "name")
        end
    end
    LuaController:call("openPopViewInLua", dic)
end

function ActivityListView_New:onEnter()
    UIComponent:call("showPopupView", 1)
    self.ui.m_listTableView:setTouchEnabled(true)
    if (isIOS()) then 
        UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", true)
    else
        UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", false)
    end
    registerScriptObserver(self, self.onGetDragonPlayoffDataCallBack, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
    registerScriptObserver(self, self.onTag1ButtonClick, "activity_cell_refresh")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)

end

function ActivityListView_New:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "activity_cell_refresh")
    self.ui.m_listTableView:setTouchEnabled(false)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", false)
    --add by shp
    require("game.dailyActivity.DailyActivityManager").unsignActivitys()
end

function ActivityListView_New:updateSpecialActivity(actId)
    local isSpeAct, endTime = DailyActivityManager.getSpecialActivityEndtime(actId)
    if isSpeAct then 
        if endTime > 0 then
            self.ui.m_timeLabel:setColor(cc.c3b(93,207,0))
            self.ui.m_timeLabel:setString( getLang("105805",CC_SECTOA(endTime)) )
            self.ui.m_timeLabel:setVisible(true)
        else
            self.ui.m_timeLabel:setVisible(false)
        end
        return true  --活动进行了特殊处理
    end
    return false
end

function ActivityListView_New:update(dt)
    local isSpecialAct = self:updateSpecialActivity(self.m_actId)
    if isSpecialAct then
        return
    end
    local m_actObj = ActivityController:call("getInstance"):call("getActObj", self.m_actId)
    if (m_actObj == nil) then
        return
    end
    self.ui.m_timeLabel:setString(m_actObj:call("getGameTickStr"))
    if not self.m_changeAdTimeCount then
        self.m_changeAdTimeCount = changeAdAllTime
    else
        self.m_changeAdTimeCount = self.m_changeAdTimeCount - changeAdDeltTime
        if self.m_changeAdTimeCount < 0 then
            self.m_changeAdTimeCount = changeAdAllTime
            self:onRightButtonClick()
        end
    end
end

function ActivityListView_New:onTag1ButtonClick(  )
    self.m_nowTag = 1
    self.ui.m_tag1Button:setEnabled(false)
    self.ui.m_tag2Button:setEnabled(true)
    self.ui:setTableViewDataSource("m_listTableView", self.m_nowActivityTbl)
    self:changeTableList(self.m_nowActivityTbl)
    self:addChangePointTag()
end
function ActivityListView_New:onTag2ButtonClick(  )
    self.m_nowTag = 2
    self.ui.m_tag1Button:setEnabled(true)
    self.ui.m_tag2Button:setEnabled(false)
    self.ui:setTableViewDataSource("m_listTableView", self.m_nextActivityTbl) 
    self:changeTableList(self.m_nextActivityTbl)
    self:addChangePointTag()
end

function ActivityListView_New:onTouchBegan(x, y)
    if self.ui.m_adLayer and isTouchInside(self.ui.m_adLayer, x, y) and self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
        return true
    end
    if (not isTouchInside(self.ui.m_touchlayer, x, y)) then 
        return false
    end
    return true
end
function ActivityListView_New:onTouchMoved(x, y) 
end
function ActivityListView_New:onTouchEnded(x, y)
    
    if not self.m_entryId then
        self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    end
end
return ActivityListView_New

