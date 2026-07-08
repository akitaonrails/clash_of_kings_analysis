local ActivityAndCrossServerView = class("ActivityAndCrossServerView",
    function()
        return PopupBaseView:create()
    end
)
ActivityAndCrossServerView.__index = ActivityAndCrossServerView

local DailyActivityManager = require("game.dailyActivity.DailyActivityManager")

function ActivityAndCrossServerView:create(entranceType)
	local view = ActivityAndCrossServerView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "EventCenter_face")
	Drequire("game.activityCenter.ActivityAndCrossServerView_ui"):create(view, 0)
	if view:initView(entranceType) then
		return view
	end
end

function ActivityAndCrossServerView:initView(entranceType)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    if serverType == ServerType.SERVER_DESPOT  then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52045391"))
        return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 506, true)
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag1Button, getLang("105383"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag2Button, getLang("132226"))

    if CCCommonUtilsForLua:isFunOpenByKey("new_portal") then
        self.ui.m_nodeNewTab:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag1Button, "")
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_tag2Button, "")
    end
    
    self:initActivityView()
    self:initCrossServerView()

    if 0 == entranceType then           --活动中心进来切到活动页签
        self:onTag1ButtonClick()
    else
        self:onTag2ButtonClick()
    end

    return true
end

function ActivityAndCrossServerView:initTableViewByOwner()
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    if CCCommonUtilsForLua:isFunOpenByKey("new_portal") then
        TableViewSmoker:createView(self.ui, "m_listTableView", "game.activityCenter.ActivityListCell04", 1, 5, "ActivityListCell04")
    else
        TableViewSmoker:createView(self.ui, "m_listTableView", "game.activityCenter.ActivityListCell02", 1, 5, "ActivityListCell02")
    end
end

function ActivityAndCrossServerView:updateTabSpr()
    self.ui.m_spr1_1:setVisible(self.m_nowTag == 2)
    self.ui.m_spr1_2:setVisible(self.m_nowTag == 1)
    self.ui.m_spr2_1:setVisible(self.m_nowTag == 1)
    self.ui.m_spr2_2:setVisible(self.m_nowTag == 2)
end

function ActivityAndCrossServerView:initActivityView()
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
    -- Dprint('ActivityAndCrossServerView:initView v_mainCityLv='..v_mainCityLv)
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
                -- Dprint('ActivityAndCrossServerView:initView v_lvShow='..v_lvShowInt..' v_isAdd='..tostring(v_isAdd)..'  name='..obj:getProperty('name'))

                --新增需求：新增开关，用于控制英雄招募活动前端显示
                --开关名：general_draw_show关，并且activity_panel表中is_general_draw=1 标志是抽卡活动   则不显示
                if not isFunOpenByKey('general_draw_show') then
                    local is_general_draw = CCCommonUtilsForLua:getPropByIdGroup('activity_panel', actId , "is_general_draw")
                    if is_general_draw == '1' then
                        v_isAdd = false
                    end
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

    --正在进行和即将开启放在一起
    self.m_allActivityTbl = {}
    for k, v in ipairs(self.m_nowActivityTbl) do
        --特殊处理回归服活动屏蔽
        if v ~= "57703" and v ~= "57704" and v ~= "57705" then 
            local data = {activityId = v, tableView = self.ui.m_listTableView}
            table.insert(self.m_allActivityTbl, data)
        end
    end

    for k, v in ipairs(self.m_nextActivityTbl) do
        --特殊处理回归服活动屏蔽
        if v ~= "57703" and v ~= "57704" and v ~= "57705" then 
            local data = {activityId = v, tableView = self.ui.m_listTableView}
            table.insert(self.m_allActivityTbl, data)
        end
    end

    -- 获取活动的详细信息 请求后台
    ActivityController:call("getInstance"):call("getActivityDetailInfo")
    self.m_startTouchPt = cc.p(0,0)
end

function ActivityAndCrossServerView:initCrossServerView()
    CCLoadSprite:call("loadDynamicResourceByName", "bank_new")

    local parent = self.ui.m_desScroll:getParent()
    local x, y = self.ui.m_desScroll:getPosition()
    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_desScroll:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(x, y))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setBounceable(true)
    scrollView:setClippingToBounds(true)
    scrollView:setDelegate()
    parent:addChild(scrollView)

    self.centerDataArr = {}
    self.xmlConfig = CCCommonUtilsForLua:getGroupByKey("cross_battlefield_UI")

    if CCCommonUtilsForLua:isFunOpenByKey("battlefield_UI_update") then
        for _, configData in pairs(self.xmlConfig) do
            local isActivityEnd = ActivityController.getInstance():isEnd(configData.activity_id)
            
            local isShow = true 
            if configData.correlationFunOpen and  configData.correlationFunOpen ~= "" then
               isShow =  CCCommonUtilsForLua:isFunOpenByKey(configData.correlationFunOpen)
            end 

            if configData.if_show == "1" and FunOpenController:isShow(string.format("act_%s", configData.activity_id)) and isActivityEnd == false and isShow then
                self:getDataByIdNew(configData)
            end
        end

        local csbManager = require("game.crossThrone.CrossServerBattleManager")

        table.sort(self.centerDataArr, function ( data1, data2 )
            local fight1 = csbManager:isInFight(data1.actId)
            local fight2 = csbManager:isInFight(data2.actId)
                
            if fight1 == true and fight2 == false then
                return false
            elseif fight1 == false and fight2 == true then
                return true
            elseif data1.state ~= data2.state then
                return data1.state > data2.state
            else
                local order1 = tonumber(data1.configData.order) or 1
                local order2 = tonumber(data2.configData.order) or 1
                return order1 < order2
            end
        end)
    else
        -- 进攻！边境矿脉！
        if FunOpenController:isShow("act_57131") then
            self:getDataById("57131")          -- 边境矿脉

            local obj57131 = ActivityController:call("getActObj", "57131")
            if obj57131 then
                obj57131:call("requestActivityDetail")
            end
        end
        -- 最强王国
        if FunOpenController:isShow("act_57155") then
            local obj = ActivityController:call("getActObj", "57155")
            if obj then
                self:getDataById("57155")      -- 17版王国远征
            else
                self:getDataById("57085")      -- 活动标注名字为新远征，感觉可能是相对14/15年的新远征，很老的活动
            end
        end
        -- 远古战场
        if FunOpenController:isShow("act_57007") then
            self:getDataById("57007")
        end
        -- 巨龙战役季后赛
        if FunOpenController:isShow("act_57070") then
            self:getDataById("57070")
        end
        
        -- 霸主争夺战 
        if FunOpenController:isShow("act_57193") then
            self:getDataById("57643")
        end
        -- 宝藏秘境
        if FunOpenController:isShow("act_57259") then
            self:getDataById("57259")
        end

        self:getDataById("57358")           -- 虚空战场
        self:getDataById("57399")           --hxq 巨龙演武场
        self:getDataById("57573")           --房间模式
        -- 开关控制显示
        self:checkOpen()

        local _obj57193 = ActivityController:call('getActObj', '57193')
        if _obj57193 then
            _obj57193:requestActivityDetail()
        end
        
        local _obj57358 = ActivityController:call('getActObj', '57358')
        if _obj57358 then
            _obj57358:requestActivityDetail()
        end
        
        local _obj57399 = ActivityController:call('getActObj', '57399')
        if _obj57399 then
            _obj57399:requestActivityDetail()
        end

        --【zb】巅峰竞技场
        if PinnacleControllerInst:isOpen() then
            self:getDataById("57631")            
        end

        local csbManager = require("game.crossThrone.CrossServerBattleManager")

        table.sort(self.centerDataArr, function ( data1, data2 )
            local fight1 = csbManager:isInFight(data1.actId)
            local fight2 = csbManager:isInFight(data2.actId)
                
            if fight1 == true and fight2 == false then
                return false
            elseif fight1 == false and fight2 == true then
                return true
            else 
                if data1.state ~= data2.state then
                    return data1.state > data2.state
                else
                    return data1.endTime > data2.endTime
                end
            end
        end)
    end

    local crossCell = "game.crossThrone.CrossServerCenterCell_New"
    local cellHeight = 200
    if CCCommonUtilsForLua:isFunOpenByKey("new_portal") then
        crossCell = "game.crossThrone.CrossServerCenterCell_NewV2"
        cellHeight = 170
    end

    for i,v in ipairs(self.centerDataArr) do
        local cell = Drequire(crossCell):create(v)
        cell:setPosition(ccp(0, (i-1)*cellHeight))
        scrollView:addChild(cell)
    end
    
    local totalHeight = #self.centerDataArr * cellHeight
    scrollView:setContentSize(CCSize(viewSize.width, totalHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - totalHeight))
    self.m_scrollView = scrollView
end

function ActivityAndCrossServerView:onGetDragonPlayoffDataCallBack(ref)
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

function ActivityAndCrossServerView:onEnter()
    self:setTitleName(getLang("663524"))--663524=战场与活动
    self.ui.m_listTableView:setTouchEnabled(true)
    if (isIOS()) then 
        UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", true)
    else
        UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", false)
    end
    registerScriptObserver(self, self.onGetDragonPlayoffDataCallBack, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
    -- registerScriptObserver(self, self.onTag1ButtonClick, "activity_cell_refresh")

    self.m_scrollView:setTouchEnabled(true)
    local function callback1(param) self:refreshView(param) end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
end

function ActivityAndCrossServerView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
    -- CCSafeNotificationCenter:unregisterScriptObserver(self, "activity_cell_refresh")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "MSG_DRAGON_PLAYOFF_TURNS_COMMAND_BACK")
    self.m_scrollView:setTouchEnabled(false)
    self.ui.m_listTableView:setTouchEnabled(false)
    UIComponent:call("getInstance"):call("setCalSubscribBtnVisbile", false)
    --add by shp
    require("game.dailyActivity.DailyActivityManager").unsignActivitys()
end

function ActivityAndCrossServerView:onTag1ButtonClick(  )
    self.m_nowTag = 1
    self.ui.m_tag1Button:setEnabled(false)
    self.ui.m_tag2Button:setEnabled(true)
    self.ui.m_listNode:setVisible(true)
    self.ui.m_listTableView:setTouchEnabled(true)
    self.ui.m_scrollNode:setVisible(false)
    self.m_scrollView:setTouchEnabled(false)
    self.ui:setTableViewDataSource("m_listTableView", self.m_allActivityTbl)
    LogController:sendUserBehaviorEvent("cityLeft", 1, "leftActBtn")
    self:updateTabSpr()
end

function ActivityAndCrossServerView:onTag2ButtonClick(  )
    self.m_nowTag = 2
    self.ui.m_tag1Button:setEnabled(true)
    self.ui.m_tag2Button:setEnabled(false)
    self.ui.m_listNode:setVisible(false)
    self.ui.m_listTableView:setTouchEnabled(false)
    self.m_scrollView:setTouchEnabled(true)
    self.ui.m_scrollNode:setVisible(true)
    self:updateTabSpr()
end

function ActivityAndCrossServerView:checkOpen()
    --神秘海域
    if CCCommonUtilsForLua:isFunOpenByKey("ek_war_main") and FunOpenController:isShow("act_57404") then
        self:getDataById("57404")           --八国国战

        local _obj57404 = ActivityController:call('getActObj', '57404')
        if _obj57404 then
            _obj57404:requestActivityDetail()
        end
    end
    --皇家角斗场
    if CCCommonUtilsForLua:isFunOpenByKey("ladder_switch") and FunOpenController:isShow("b_arena") then
        self:getDataById("57433")
        
        local _obj57433 = ActivityController:call("getActObj", "57433")
        if _obj57433 then
            _obj57433:requestActivityDetail()
        end 
    end
    -- 2019·梦天使大赛
    if CCCommonUtilsForLua:isFunOpenByKey("WorldCup_entrance") then
        self:getDataById("57451")
        
        local _obj57451 = ActivityController:call("getActObj", "57451")
        if _obj57451 then
            _obj57451:requestActivityDetail()
        end 
    end
    -- 商旅活动
    if CCCommonUtilsForLua:isFunOpenByKey("bodyguard") then
        self:getDataById("57473")
    end
    -- 联盟对决
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_duel") then
        self:getDataById("57510")
        
        local _obj57510 = ActivityController:call("getActObj", "57510")
        if _obj57510 then
            _obj57510:requestActivityDetail()
        end 
    end
    -- CoK战队锦标赛
    if CCCommonUtilsForLua:isFunOpenByKey("wcb_on") then
        self:getDataById("57546")
        
        local _obj57546 = ActivityController:call("getActObj", "57546")
        if _obj57546 then
            _obj57546:requestActivityDetail()
        end 
    end
    -- 欢乐争霸
    if CCCommonUtilsForLua:isFunOpenByKey("wcb_free_on") and FunOpenController:isShow("act_57549") then
        self:getDataById("57549")
        
        local _obj57549 = ActivityController:call("getActObj", "57549")
        if _obj57549 then
            _obj57549:requestActivityDetail()
        end 
    end
    -- 巨龙战役
    if CCCommonUtilsForLua:isFunOpenByKey("dragon_S8") and FunOpenController:isShow("ui_dragons8") then
        self:getDataById("57016")           -- 巨龙战场
        local obj57016 = ActivityController:call("getActObj", "57016")
        if obj57016 then
            obj57016:call("requestActivityDetail")
        end
    end

    if CCCommonUtilsForLua:isFunOpenByKey("worldcup_S4") then
        self:getDataById("57160")           -- COK世界杯
        local obj57160 = ActivityController:call("getActObj", "57160")
        if obj57160 then
            obj57160:requestActivityDetail()
        end
    end

    -- 联盟锦标赛
    if CCCommonUtilsForLua:isFunOpenByKey("alliance_tournament") then
        self:getDataById("57632")
        
        local _obj57632 = ActivityController:call("getActObj", "57632")
        if _obj57632 then
            _obj57632:requestActivityDetail()
        end 
    end

    -- 决战暗影岛
    if CCCommonUtilsForLua:isFunOpenByKey("n_fight")
        and require("game.NightArena.NA_Controller").getInstance():isUnlockConditionMet() then
        self:getDataById("57645")
    end

    --新海域
    if CCCommonUtilsForLua:isFunOpenByKey("sa_war_map") 
    and FunOpenController:isShow("act_57655") then
        self:getDataById("57655")  

        local _obj57655 = ActivityController:call('getActObj', '57655')
        if _obj57655 then
            _obj57655:requestActivityDetail()
        end
    end

    --领土战
    --领土战首页ui资源较大，提前加载
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face2")
    if CCCommonUtilsForLua:isFunOpenByKey("territorial_war") 
    and FunOpenController:isShow("act_57685") and (not isCrossServerNow()) then 
        self:getDataById("57685")

        local _obj57685 = ActivityController:call('getActObj', '57685')
        if _obj57685 then
            _obj57685:requestActivityDetail()
        end
    end
end

function ActivityAndCrossServerView:getDataById( actId )
    local obj = ActivityController:call("getActObj", actId)
    if nil ~= obj then
        local configData = nil
        for _, data in pairs(self.xmlConfig) do
            if data.activity_id == actId then
                configData = data
                break
            end
        end
        if nil == configData or configData.if_show == "0" then
            return
        end
        local nowtime = GlobalData:call("getWorldTime")
        local endTime = 0
        local stageObj = obj:call("getCurActivityStageAndLeftTime")
        local case_cond = 99
        if stageObj and stageObj.curStage then
            case_cond = stageObj.curStage
        end

        local sT = atoi(obj:getProperty("startTime"))
        local eT = atoi(obj:getProperty("endTime"))
        if nowtime >= sT  and nowtime < eT then
            endTime = eT
        elseif nowtime < sT then
            endTime = sT
        end

        local tbl= {}
        tbl.actId = actId
        tbl.state = case_cond
        tbl.endTime = endTime
        tbl.configData = configData
        table.insert(self.centerDataArr, tbl)
    end
end

function ActivityAndCrossServerView:getDataByIdNew( configData )
    if not string.isNilOrEmpty(configData.funName) 
    and not CCCommonUtilsForLua:isFunOpenByKey(configData.funName) then
        return
    end

    local actId = configData.activity_id
    local obj = ActivityController:call("getActObj", actId)
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local endTime=0;
    local state=-1;
    local tbl= {}
    if nil ~= obj then
        local stageObj = obj:call("getCurActivityStageAndLeftTime")
        local case_cond = 99
        if stageObj and stageObj.curStage then
            case_cond = stageObj.curStage
        end

        local sT = tonumber(obj:getProperty("startTime"))
        local eT = tonumber(obj:getProperty("endTime"))
        if nowtime >= sT  and nowtime < eT then
            endTime=eT
        elseif nowtime < sT then
            endTime=sT
        else
            endTime=0
        end

        tbl.actId = actId
        tbl.state = case_cond
        tbl.endTime = endTime
        tbl.configData = configData
        -- tbl.permanent = ("1" == configData.permanent)
        table.insert(self.centerDataArr, tbl)

        if obj.requestActivityDetail then
            obj:requestActivityDetail()
        else
            obj:call("requestActivityDetail")
        end
    end

end

function ActivityAndCrossServerView:refreshView( params )
    local tbl = dictToLuaTable(params)
    dump(tbl, "ActivityAndCrossServerView:refreshView tbl~~~")

    if tbl.state and tbl.turns then
        local state=tonumber(tbl.state) or 0
        local turns=tonumber(tbl.turns) or 0
        if state<2 or state>6 then
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("DragonPlayoffView"), "name")
            LuaController:call("openPopViewInLua", dict)
        else
            if turns<4 then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("DragonPlayoffAgainstView"), "name")
                LuaController:call("openPopViewInLua", dict)
            else
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("DragonPlayoffKnockView"), "name")
                LuaController:call("openPopViewInLua", dict)
            end
        end
    end
end

return ActivityAndCrossServerView

