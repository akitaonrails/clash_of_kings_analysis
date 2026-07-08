local SkyBattlefieldController =
    require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

local satateArr = {
    ["3"] = "52661414",
    ["1"] = "52661415",
    ["2"] = "52661416"
}

local SBFBattleStageIllustrateDaily =
    class(
    "SBFBattleStageIllustrateDaily",
    function()
        return PopupBaseView:create()
    end
)

local StageIllustrateDailyCell =
    class(
    "StageIllustrateDailyCell",
    function()
        return CCLayer:create()
    end
)

SBFBattleStageIllustrateDaily.__index = SBFBattleStageIllustrateDaily

--说明界面 参数：dialog
function SBFBattleStageIllustrateDaily:create(text, params)
    CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_inner_face")

    local view = SBFBattleStageIllustrateDaily.new()
    local ccbi = params and params.ccbi or "SBFBattleStageIllustrateDaily.ccbi"
    utils.getExtendClass("Template_ui"):create(view, ccbi, 5, nil, false, {"onClickBack", "onRankClick"})
    --Drequire("game.FestivalActivities.SBFBattleStageIllustrateDaily_ui"):create(view)
    if view:initView(text, params) then
        return view
    end
end

function SBFBattleStageIllustrateDaily:initView(text, params)
    self:registerTouchFuncs()
    self.ui.m_Title:setString(getLang("52661418"))
    self.m_campCtrl = SBFCampCtrl.getInstance()
    self.campCars = {}

    -- 默认为自己的阵营
    self.ui.m_pLabelTTF5:setString(getLang("52661417"))
    self.ui.m_pLabelTTF5:setVisible(false)

    self:initButtonInfo()
    self:initCamPcars()
    self:initTableView()

    self:updateViewState()

    return true
end

function SBFBattleStageIllustrateDaily:getCampId()
    return self.campInfos[tostring(self.m_selectIndex)]
end

function SBFBattleStageIllustrateDaily:getCarsByCampId()
    return self.campCars[self:getCampId()] or {}
end

function SBFBattleStageIllustrateDaily:updateViewState()
    local count = #self:getCarsByCampId()
    self.m_tableView:setVisible(count ~= 0)
    self.ui.m_pLabelTTF5:setVisible(count == 0)

    for i = 2, 5, 1 do
        self.ui["m_rankBtn" .. i]:setEnabled(i ~= self.m_selectIndex + 1)
    end
end

function SBFBattleStageIllustrateDaily:onRankClick(pSender, event)
    local tag = pSender:getTag()
    if tag == self.m_selectIndex then
        return
    end
    self.m_selectIndex = tag
    self.m_tableView:reloadData()

    self:updateViewState()
end

function SBFBattleStageIllustrateDaily:initButtonInfo()
    self.campInfos = {}
    for key, v in pairs(self.m_campCtrl.m_allCampData) do
        local side = tonumber(v.side)

        self.campInfos[v.side] = v.cId

        if tonumber(v.cId) == self.m_campCtrl.m_cId then
            self.m_selectIndex = v.side
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn" .. side + 1], getLang("52661046"))
        else
            local campName = SBFCampCtrl.getInstance():getCampName(v, v.angelType)
            CCCommonUtilsForLua:setButtonTitle(self.ui["m_rankBtn" .. side + 1], campName)
        end
    end
end

local function adaptLabel(label1, label2)
    local px, py = label1:getPosition()
    local lblSize = label1:getContentSize()
    label2:setPosition(cc.p(px + lblSize.width, py))
end

function SBFBattleStageIllustrateDaily:initCamPcars()
    for _, car in pairs(SBFMController.getInstance().marchInfos or {}) do
        if car:isDarts() and car.type ~= 3 then
            if not self.campCars[tostring(car.campId)] then
                self.campCars[tostring(car.campId)] = {}
            end

            table.insert(self.campCars[tostring(car.campId)], car)
        end
    end

    for _, cars in pairs(self.campCars or {}) do
        table.sort(
            cars,
            function(a, b)
                return tonumber(a.indexNum) < tonumber(b.indexNum)
            end
        )
    end
    Dprint("")
end

function SBFBattleStageIllustrateDaily:onClickBack()
    self:call("closeSelf")
end

function SBFBattleStageIllustrateDaily:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchNode, x, y) then
        self.touchType = 1
    end
    return true
end

function SBFBattleStageIllustrateDaily:onTouchMoved(x, y)
end

function SBFBattleStageIllustrateDaily:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchNode, x, y) == false then
        PopupViewController:call("removePopupView", self)
    end
end

function SBFBattleStageIllustrateDaily:initTableView()
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_nodeDesc:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab)
                return self:numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_nodeDesc:addChild(self.m_tableView)
    end
    self.m_tableView:reloadData()
end

function SBFBattleStageIllustrateDaily:onMarchBackGotoTarget(dict)
    local data = dictToLuaTable(dict)
    local march = SBFMController.getInstance():getMarchInfo(data.id)
    if march then
        local x, y = march:getLocation()
        local pos = WorldController:call("getTilePointByViewPoint", ccp(x, y))

        if pos and pos.x ~= -1 and pos.y ~= -1 then
            PopupViewController:call("forceClearAll", true)
            if SceneController:call("getCurrentSceneId") == 11 then
                WorldMapView:call("gotoTilePoint", pos)
            end
        end
    else
        self:onClickBack()
    end
end

function SBFBattleStageIllustrateDaily:onEnter()
    registerScriptObserver(self, self.onMarchBackGotoTarget, "SBFM_COMMERCIAL_GOTOTARGET")
end

function SBFBattleStageIllustrateDaily:onExit()
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_GOTOTARGET")
end

function SBFBattleStageIllustrateDaily:cellSizeForTable(table, idx)
    return 560, 64
end

function SBFBattleStageIllustrateDaily:tableCellAtIndex(table, idx)
    local dataArr = self:getCarsByCampId()

    if (idx >= #dataArr) then
        return
    end
    local cell = table:dequeueCell()
    if not cell then
        cell = StageIllustrateDailyCell:create() --默认为0
    end
    cell:updateView(dataArr[idx + 1], self)
    return cell
end

function SBFBattleStageIllustrateDaily:numberOfCellsInTableView(table)
    return #self:getCarsByCampId()
end
----------------StageIllustrateDailyCell---------------------------

function StageIllustrateDailyCell:create()
    local view = StageIllustrateDailyCell.new()
    utils.getExtendClass("Template_ui"):create(view, "StageIllustrateDailyCell.ccbi", 0, nil, false, {"onBattle"})
    if view:initView() == false then
        return nil
    end
    return view
end

function StageIllustrateDailyCell:initView()
    --self:registerTouchFuncs()
    registerNodeEventHandler(self)
    self:initTouchHandle()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_pControlButton9, getLang("108536"))
    -- 108536

    return true
end

function StageIllustrateDailyCell:initTouchHandle()
    local function touchHandle(eventType, x, y)
        if x == nil or y == nil then
            return false
        end

        if type(x) ~= "number" or type(y) ~= "number" then
            return false
        end

        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self.ui.m_pLayerGoto:registerScriptTouchHandler(touchHandle)
    self.ui.m_pLayerGoto:setTouchEnabled(true)
    self.ui.m_pLayerGoto:setSwallowsTouches(false)
end

function StageIllustrateDailyCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_pLayerGoto, x, y)) then
        self.m_touchPoint = ccp(x, y)
        return true
    end

    return false
end

function StageIllustrateDailyCell:onTouchEnded(x, y)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then
        return
    end

    self:onGoto()
end

function StageIllustrateDailyCell:onEnter()
    registerScriptObserver(self, self.refreshView, "SBFM_COMMERCIAL_ASSISTVIEW")
end

function StageIllustrateDailyCell:onExit()
    self:closeSchedule()
    unregisterScriptObserver(self, "SBFM_COMMERCIAL_ASSISTVIEW")
end

function StageIllustrateDailyCell:refreshView(param)
    local data = dictToLuaTable(param)

    if self.marchInfo.uuid ~= data.infoDic.uuid then
        return
    end
    local marchInfo = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)
    if not marchInfo then
        self.parent:onClickBack()
        return
    end

    if data.cur and data.max then
        local cur = CC_CMDITOA(atoi(data.cur))
        local max = CC_CMDITOA(atoi(data.max))

        self.reinforce = atoi(data.max) - atoi(data.cur)

        if self.reinforce > 0 then
            --  self.parent:onClickBack()
            local view =
                Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(
                -172,
                marchInfo.uuid,
                "SBFM_COMMERCIAL_ASSIST",
                self.reinforce
            )
            PopupViewController:addPopupInView(view)
            SBFMController.getInstance():getMarchTime(marchInfo.uuid)
        else
            --已达援助最大上线
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("115598"))
        end
    end
    
end

function StageIllustrateDailyCell:updateView(marchInfo, parent)
    self:closeSchedule()

    self.marchInfo = marchInfo
    self.parent = parent

    self.ui.m_pNodeIcon:removeAllChildren()

    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("tiankongzhanchangbuchong05.png")
    if frame then
        local icon = cc.Sprite:createWithSpriteFrame(frame)
        icon:setScale(0.55)
        self.ui.m_pNodeIcon:addChild(icon)
    end

    self.ui.m_pLabelName:setString(getLang("52661123") .. self.marchInfo.indexNum or 0)
    self.ui.m_pLabelPosLine:setString("_________")
    adaptLabel(self.ui.m_pLabelName, self.ui.m_pNode11)
    if not self.v_scheduleId then
        self.v_scheduleId =
            self:getScheduler():scheduleScriptFunc(
            function(dt)
                self:updateTime(dt)
            end,
            1,
            false
        )
        self:updateTime()
    end
end

function StageIllustrateDailyCell:onGoto()
    local march = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)
    if march then
        local x, y = march:getLocation()
        local pos = WorldController:call("getTilePointByViewPoint", ccp(x, y))

        if pos and pos.x ~= -1 and pos.y ~= -1 then
            PopupViewController:call("forceClearAll", true)
            if SceneController:call("getCurrentSceneId") == 11 then
                WorldMapView:call("gotoTilePoint", pos)
            end
        end
    else
        self.parent:onClickBack()
    end
end

function StageIllustrateDailyCell:getCampId(campId) --获得建筑初始阵营
    if not campId then
        return -1
    end

    if campId == "" then
        return -1
    end

    return tonumber(campId)
end

-- 1 援助 2/3 单人攻击
function StageIllustrateDailyCell:onBattle()
    local state = self:updateBtnState()

    if state == 1 then
        SBFMController.getInstance():reinforce(self.marchInfo.uuid)
    else
        self:attack()
    end
end

function StageIllustrateDailyCell:attack()
    local current = WorldController:call("getCurrentMarchCount")
    local max = WorldController:call("getMaxMarchCount")

    if current >= max then
        WorldController:call("showMarchAlert", max)
        return
    end

    local marchInfo = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)
    if not marchInfo then
        self.parent:onClickBack()
        return
    end

    if marchInfo:isDarts() and marchInfo:isProtect() then
        local myCampId = SkyBattlefieldController.myCampId
        local curCampId = SkyBattlefieldController:getMarchCampId(marchInfo)

        if myCampId ~= curCampId then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52661105"))
            return
        end
    end
    local function doAttack()
        -- self.parent:onClickBack()
        local view =
            Drequire("game.CommonPopup.BattleView"):createViewForSkyMineEscort(
            -170,
            marchInfo.uuid,
            "SBFM_COMMERCIAL_ATTACK"
        )
        PopupViewController:addPopupInView(view)
        SBFMController.getInstance():getMarchTime(marchInfo.uuid)
    end

    -- 战争守护期间劫镖，弹窗提醒破罩，同攻击城堡
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(doAttack))
    else
        doAttack()
    end
    return
end
-- 1 抢夺中 165176
-- 2 被抢夺

function StageIllustrateDailyCell:updateState()
    local marchInfo = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)

    if not marchInfo then
        return 3
    end

    local skyoet = tonumber(marchInfo.obtainEndTime or 0)
     --占领倒计时
    local sky_camp_id = self:getCampId(marchInfo.campId) --初始阵营
    local sky_occupy_camp_id = self:getCampId(marchInfo.obtainCampId) --占领占领阵营
    local sky_temporary_camp_id = self:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营

    if self:isCarTimeOver(skyoet) and (sky_temporary_camp_id ~= -1) then
        return 1
    end

    if sky_occupy_camp_id ~= sky_camp_id and sky_occupy_camp_id ~= -1 then
        return 2
    end

    return 3
end

function StageIllustrateDailyCell:isCarTimeOver(time) --时间是否过期 时间戳 秒
    if not time then
        return false
    end

    if time <= 0 then
        return false
    end

    local nowTime = WorldController:call("getTime")
    return time >= nowTime
end

function StageIllustrateDailyCell:updateBtnState()
    local marchInfo = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)

    if not marchInfo then
        return 3
    end

    local myCampId = SkyBattlefieldController.myCampId

    local skyoet = tonumber(marchInfo.obtainEndTime or 0)
     --占领倒计时
    local sky_camp_id = self:getCampId(marchInfo.campId) --初始阵营
    local sky_occupy_camp_id = self:getCampId(marchInfo.obtainCampId) --占领占领阵营
    local sky_temporary_camp_id = self:getCampId(marchInfo.sky_temporary_camp_id) -- 临时阵营

    if self:isCarTimeOver(skyoet) and (sky_temporary_camp_id ~= -1) then
        if sky_temporary_camp_id == myCampId then
            return 1
        else
            return 2
        end
    end

    if sky_occupy_camp_id ~= sky_camp_id and sky_occupy_camp_id ~= -1 then
        if sky_occupy_camp_id == myCampId then
            return 1
        else
            return 2
        end
    end

    if sky_occupy_camp_id == -1 and sky_occupy_camp_id == -1 then
        if sky_camp_id == myCampId then
            return 1
        else
            return 2
        end
    end

    if sky_occupy_camp_id == sky_camp_id and sky_occupy_camp_id == myCampId then
        return 1
    end

    return 3
end

function StageIllustrateDailyCell:updateTime(dt)
    local marchInfo = SBFMController.getInstance():getMarchInfo(self.marchInfo.uuid)
    if marchInfo then
        local x, y = marchInfo:getLocation()
        if x and y then
            local point = WorldController:call("getTilePointByViewPoint", ccp(x, y))
            --  local curPIndex = WorldController:call("getIndexByPoint", point)
            --矿车坐标
            self.ui.m_pLabelPos:setString("    (" .. getLang("113104", point.x, point.y) .. ")")
        end

        local satate = self:updateState()
        self.ui.m_pMarqueeState:setString(getLang(satateArr[tostring(satate)]) or "")
    else
        self:closeSchedule()
    end
end

function StageIllustrateDailyCell:closeSchedule()
    -- body
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        self.v_scheduleId = nil
    end
end

return SBFBattleStageIllustrateDaily
