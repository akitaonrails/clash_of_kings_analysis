--[[ 
    龙列表界面
 ]]
local DragonListNewView = class("DragonListNewView",function ( )
	return PopupBaseView:create()
end)
DragonListNewView.__index = DragonListNewView

local column = 4 --每行展示的个数

function DragonListNewView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    CCLoadSprite:call("loadDynamicResourceByName", "BattleBook_face")
	local view = DragonListNewView.new()
	Drequire("game.NewDragon.NewDragon_V2.DragonListNewView_ui"):create(view)
	view:initView()
	return view
end

function DragonListNewView:initView()    
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.ui.m_bagNode:setPositionY(self.ui.m_bagNode:getPositionY() + Cocos_iPhoneXBottomSpace)
	end

    LuaScriptGuideController:getInstance():addUI("DragonMain_INF_1", self.ui.btn_dragonBag)

    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
    local advancedMgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
   -- if not advancedMgrIns:checkOpen() then
    if  (not advancedMgrIns:checkOpen()) or  isFunOpenByKey("onNostalgicDragon")   then
        -- local frame = CCLoadSprite:call('getSF', 'item.png')
        -- if frame then
        --     self.ui.btn_dragonBag:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        --     self.ui.btn_dragonBag:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        --     self.ui.btn_dragonBag:setPreferredSize(cc.size(80,80))
        -- end
        self.ui.m_bagNode:setPositionX(0)
        self.ui.m_bagNode:setPositionY(0)
        self.ui.m_bagTxt:setString(getLang('102160'))
        self.ui.m_allSkillNode:setVisible(false)
        self.ui.m_appreciateNode:setVisible(false)
    else
        advancedMgrIns:initAllAdvancedData()
        self.ui.m_allSkillTxt:setString(getLang('9711697'))
        self.ui.m_appreciateTxt:setString(getLang('221292'))
        self.ui.m_bagTxt:setString(getLang('102160'))
        self.ui.m_advancedTxt:setString(getLang('190010'))
        self.ui.m_bagNode:setPositionY(0)
    end

    --背包红点
    self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redQuery = self.shopMgr:getRedQuery()
    gNotifierCenter:listen(self.shopMgr:getRedChangeEvent(), self.refreshRedDot, self)
    self:refreshRedDot()

    if not PowerCtrl:getInstance():isOpenDragonPower() then
        --获取数据，处理
        self:refreshView()
    end
     
    if CCCommonUtilsForLua:isFunOpenByKey("new_player_guide_2026") then
          LuaScriptGuideController:getInstance():push("54073574") --情
    end 

    -- 龙穴第一条龙引导：需拥有龙语神殿建筑(431000)，怀旧服额外判断开服时间，非怀旧服只判断功能开关
    -- 延迟一帧触发，确保 TableView cell 已渲染到屏幕，UI_First_Dragon_Item 已注册
    if GlobalDataCtr.checkIsGreenServer() and CCCommonUtilsForLua:isFunOpenByKey("dragon_spell") and (tonumber(FunBuildController:call("getBuildLvByType", 431000)) or 0) > 0 then
        local scatter = require("unlock_system.UnlockConditionSettingStore").getScatterByName("dragon_spell_unlock_condition")
        local  shouldPushGuide = scatter ~= "" and require("unlock_system.UnlockController").getInstance():checkWithDetail({ scatter_spec_detail = scatter })
       
        if shouldPushGuide then
            local entryId
            entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function()
                cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entryId)
                LuaScriptGuideController:getInstance():push("54073601")
            end, 0, false)
        end
    end
   
end

function DragonListNewView:refreshView( )
    self.m_openGradeData = {} --可升阶龙
    self.m_closeGradeData = {} --不可升阶龙
    self.m_dragonTotalData={} --所有龙
    self.m_totalData = {} --总数据,包含横线
    self.m_dragonData = {} --所有龙的数据，滑动列表数据
    
    -- 已获得的龙
    local obtainDragon = {}
    for i, v in ipairs(DragonController:call("getDragonTotalUuid") or {}) do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", v)
        if dragonInfo ~= nil then
            local baseId = dragonInfo:call("getBaseId")
            obtainDragon[baseId] = v
        end
    end

    local isGroup = true --true:不分组 false：分升阶，带标签
    for k, v in pairs(CCCommonUtilsForLua:getGroupByKey("dragon_base") or {}) do
        if CCCommonUtilsForLua:call("isPropOnById", k) then
            local dragonData = {}           
            dragonData.order = atoi(v.order)
            dragonData.baseInfo = v
            dragonData.baseId = k
            dragonData.isCanUnLock = 1

            --是否拥有
            if obtainDragon[k] == nil then
                dragonData.obtain = 0
                dragonData.uuid = ""
                dragonData.isCanUnLock = 0
                --查看是否符合解锁条件:龙蛋碎片和文明条件
                if v.egg_piece_id ~= nil then
                    local tbl = string.split(v.egg_piece_id, ";")
                    local eggPieceId = atoi(tbl[1])
                    local eggNeedNum = atoi(tbl[2])
                    local toolInfo = ToolController:call("getToolInfoByIdForLua", atoi(eggPieceId))
                    local curNum = 0
                    if toolInfo ~= nil and toolInfo:call("getCNT") > 0 then
                        curNum = toolInfo:call("getCNT")
                    end
                    if curNum >= eggNeedNum then
                        dragonData.isCanUnLock = 1
                    end
                else
                    if string.isNilOrEmpty(v.reputation_condition) == false then
                        local civiTbl = string.split(v.reputation_condition, ";")
                        local needType = atoi(civiTbl[1])
                        local needLv = atoi(civiTbl[2])
                        local curType = CivilizationController:getCivilizationType()
                        local curLevel = CivilizationController:getCurCivilizationPrestigeLevel()  -- 当前文明等级
                        if curType == needType and curLevel >= needLv then
                            dragonData.isCanUnLock = 1
                        end
                    end
                end                
            else
                dragonData.obtain = 1
                dragonData.uuid = obtainDragon[k]
                local dragonInfo = DragonController:call("getDragonInfoByUuid", dragonData.uuid)
                if dragonInfo ~= nil then
                    local state = dragonInfo:call("getState")
                    local level = dragonInfo:call("getLevel")
                    dragonData.state = atoi(state)
                    dragonData.level = atoi(level)
                end
            end
            if isGroup == false then
                if atoi(v.openGrade) == 1 then
                    dragonData.openGrade = 1
                    self.m_openGradeData[#self.m_openGradeData+1] = dragonData
                else
                    dragonData.openGrade = 0
                    self.m_closeGradeData[#self.m_closeGradeData+1] = dragonData
                end
            else
                self.m_dragonTotalData[#self.m_dragonTotalData+1] = dragonData
            end
        end
    end

    --排序规则：是否获得 > 是否可激活 > 等级 > 状态
    function sort(a,b)
        if a.obtain ~= b.obtain then
            return a.obtain > b.obtain
        else
            --可激活优先
            if a.isCanUnLock ~= b.isCanUnLock then
                return a.isCanUnLock > b.isCanUnLock
            end
            if a.obtain == 1 then
                if a.levle == b.level then
                    return a.state > b.state
                else
                    return a.level > b.level
                end
            else
                return a.order < b.order
            end
        end
    end
    if isGroup == false then
        table.sort(self.m_closeGradeData, sort)
        table.sort(self.m_openGradeData,sort)        
    else
        table.sort(self.m_dragonTotalData, sort)
    end

    --4个一组
    if isGroup == false then
        local cellArray = {}       
        cellArray.type = 0 --可升阶Line
        table.insert(self.m_totalData,cellArray)
        for i=1,#self.m_openGradeData,column do
            local cellArray = {}
            cellArray.type = 1 --数据
            cellArray.parent = self
            cellArray.data = {}
            for j=i,i+column-1 do
                if j <= #self.m_openGradeData then
                    table.insert(cellArray.data,self.m_openGradeData[j])
                    local dataCell = {grade = 1,info = self.m_openGradeData[j]}
                    table.insert(self.m_dragonData,dataCell)
                end
            end
            table.insert(self.m_totalData,cellArray)
        end

        local cellArray = {}
        cellArray.type = 2 --不可升阶Line
        table.insert(self.m_totalData,cellArray)
        for i=1,#self.m_closeGradeData, column do
            local cellArray = {}
            cellArray.type = 1
            cellArray.parent = self
            cellArray.data = {}
            for j=i,i+column-1 do
                if j <= #self.m_closeGradeData then
                    table.insert(cellArray.data,self.m_closeGradeData[j])
                    local dataCell = {grade = 0,info = self.m_closeGradeData[j]}
                    table.insert(self.m_dragonData,dataCell)
                end
            end
            table.insert(self.m_totalData,cellArray)
        end
    else
        local cellArray = {}
        for i=1,#self.m_dragonTotalData, column do
            local cellArray = {}
            cellArray.type = 1
            cellArray.parent = self
            cellArray.data = {}
            for j=i,i+column-1 do
                if j <= #self.m_dragonTotalData then
                    table.insert(cellArray.data,self.m_dragonTotalData[j])
                    local dataCell = {grade = 0,info = self.m_dragonTotalData[j]}
                    table.insert(self.m_dragonData,dataCell)
                end
            end
            table.insert(self.m_totalData,cellArray)
        end 
    end

    self.ui:setTableViewDataSource("m_ListView", self.m_totalData)
end

--提供打开某一条龙的界面
function DragonListNewView:openDragonViewByUuid(Uuid,BaseId)
    local DragonCave_New = myRequire("game.NewDragon.NewDragon_V2.DragonCave_New_V2")
    local view = DragonCave_New:create({uuid = Uuid, baseId = BaseId, parent = self})
    PopupViewController:call("addPopupInView", view)
    return view
end

function DragonListNewView:cellSizeForTable(tab, idx)
    Dprint('DragonListNewCell:refreshCell.')
    if self.m_totalData[idx+1].type == 1 then
        return 640,200
    else
        return 640,60
    end
end

function DragonListNewView:openFirstDragon()
    local targetDragon = nil
    local wantBaseId = "109000"
    if self.m_dragonData then
        for _, cell in ipairs(self.m_dragonData) do
            local info = cell and cell.info
            if info and tostring(info.baseId) == wantBaseId then
                targetDragon = cell
                break
            end
        end
    end
    if not targetDragon then
        targetDragon = self.m_dragonData and self.m_dragonData[1]
    end
    if targetDragon and targetDragon.info then
        self:openDragonViewByUuid(targetDragon.info.uuid, targetDragon.info.baseId)
    end
end

function DragonListNewView:onEnter()
    self:call("setTitleName", getLang("4200137"))   --4200137=龙穴
	local function refresh()
		self:refreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.DragonListNewView.refreshView")

    local function afterUseEgg()
        self:refreshView()
    end
    local handler2 = self:registerHandler(afterUseEgg)
    CCSafeNotificationCenter:registerScriptObserver(self,handler2,"msg_refreash_tool_data")
  
    local function afterGetBookData()
        self:refreshList()
    end
    local handler3 = self:registerHandler(afterGetBookData)
    CCSafeNotificationCenter:registerScriptObserver(self,handler3,"MSG_GET_BOOK_DATA")

    if PowerCtrl:getInstance():isOpenDragonPower() then
        --获取数据，处理
        self:refreshView()
    end
    
    registerScriptObserver(self, self.openFirstDragon, "Msg_x_choose_first_dragon")
end


function DragonListNewView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.DragonListNewView.refreshView")
    CCSafeNotificationCenter:unregisterScriptObserver(self,"msg_refreash_tool_data")
    CCSafeNotificationCenter:unregisterScriptObserver(self,"MSG_GET_BOOK_DATA")
    unregisterScriptObserver(self, "Msg_x_choose_first_dragon")
end

function DragonListNewView:refreshList()
    if PowerCtrl:getInstance():isOpenDragonPower() and self.m_totalData ~= nil then
        self.ui:setTableViewDataSource("m_ListView", self.m_totalData)
    end
end

function DragonListNewView:onClickBag(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    DragonManager.openDragonBag()
end

function DragonListNewView:onClickAdvanced(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedView"):create()
    PopupViewController:addPopupInView(view)
end

function DragonListNewView:onClickAllHadSkill(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.NewDragon.DragonSkillOwn.DragonSkillOwnView"):create()
    PopupViewController:addPopupInView(view)
end

function DragonListNewView:onClickAppreciate(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    local view = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAppreciate"):create()
    PopupViewController:addPopupInView(view)
end

function DragonListNewView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end

function DragonListNewView:refreshRedDot()
    local showRedDot = self.redQuery:checkHaveRedDots()
    if self.redDot then
        self.redDot:setVisible(showRedDot)
    elseif showRedDot and not self.redDot then
        self.redDot = utils.getExtendClass("redDot"):create()
        self.redDot:setPosition(cc.p(30,30))
        self.ui.m_bagNode:addChild(self.redDot)
    end
end

return DragonListNewView