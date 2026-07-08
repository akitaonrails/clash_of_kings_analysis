--[[ 
    怪物猎人界面
    2020.4.27   Awen
 ]]
local integrateTeamHuntView = class("integrateTeamHuntView", function() return cc.Layer:create() end)
integrateTeamHuntView.__index =  integrateTeamHuntView

local TeamHuntController = require("game.WelfareIntegrate.teamHunt.integrateTeamHuntController").getInstance()

function integrateTeamHuntView:create(viewSize)
 local view = integrateTeamHuntView.new()
    Drequire("game.WelfareIntegrate.teamHunt.integrateTeamHuntView_ui"):create(view, 0, viewSize)
    if view:initView(viewSize, controller) then
        return view
    end
    return false
end

function integrateTeamHuntView:initView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    
    self.tabIndex = 0
    TeamHuntController:reqData()
    return true
end

function integrateTeamHuntView:refresh()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("integrateTeamHunt"), "1")
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)

    self.ui.m_btnTab0:setEnabled(self.tabIndex ~= 0)
    self.ui.m_btnTab1:setEnabled(self.tabIndex ~= 1)
    self.ui.m_btnTab2:setEnabled(self.tabIndex ~= 2)

    self.ui.m_node0:setVisible(self.tabIndex == 0)
    self.ui.m_node1:setVisible(self.tabIndex == 1)
    self.ui.m_node2:setVisible(self.tabIndex == 2)

    if self.tabIndex == 0 then
        if self.isSetTaskList == nil then
            self:refreshTask()
        end

    elseif self.tabIndex == 1 then
        local total = 0
        if TeamHuntController.ItemArray then
            if self.ui.m_nodeItem:getChildrenCount() == 0 then
                local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",TeamHuntController.ItemArray[1],"icon")
                if not string.isNilOrEmpty(iconName) then
                    local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", iconName))
                    CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, 40)
                    self.ui.m_nodeItem:addChild(iconSpr)
                end
            end

            for i,v in ipairs(TeamHuntController.ItemArray or {}) do
                local tInfo= ToolController:call("getToolInfoByIdForLua", atoi(v))
                if tInfo then
                    total = total + tInfo:call("getCNT")
                end
            end
        end
        self.ui.m_labelCount:setString(string.format("1/%d", total))

    elseif self.tabIndex == 2 then
        if self.ui.m_nodeBox:getChildrenCount() == 0 and TeamHuntController.BoxArray then
            local view = Drequire("game.CommonPopup.CommonProgressView").create(TeamHuntController.BoxArray, 600)
            if view then
                self.ui.m_nodeBox:addChild(view)
            end
        end

        if self.ui.m_nodeRank:getChildrenCount() == 0 then
            local configLocal = {
                name = "team_hunt",
                id = "35366016"
            }
            local _layer = Drequire("game.CommonPopup.commonRank.CommonRankView"):createWithConfigId(
                    configLocal.id, configLocal.name, self.ui.m_nodeRank:getContentSize()
                )
    
            self.ui.m_nodeRank:addChild(_layer)
        end
    end
end

function integrateTeamHuntView:refreshTask()
    if TeamHuntController.TaskArray and #TeamHuntController.TaskArray > 0 then
        self.ui:setTableViewDataSource("m_tableView", TeamHuntController.TaskArray)
        self.isSetTaskList = true
    end
end

function integrateTeamHuntView:updateView()
    if TeamHuntController.Time then
        local result = TeamHuntController.Time - GlobalData:call("getWorldTime")
        if result > 0 then
            self.ui.m_labelTime:setString(getLang("164056", format_time(result)))  -- 164056=剩余时间：{0}
        else
            self.ui.m_labelTime:setVisible(false)
            if self.scheduler then
                self:getScheduler():unscheduleScriptEntry(self.scheduler)
            end
        end
    end
end

function integrateTeamHuntView:onEnter()
    registerScriptObserver(self, self.refresh, "integrateTeamHuntView:refresh")
    registerScriptObserver(self, self.refreshTask, "integrateTeamHuntView:refreshTask")
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
    self.scheduler = self:getScheduler():scheduleScriptFunc(function(dt) self:updateView() end, 1, false)
end

function integrateTeamHuntView:onExit()
    unregisterScriptObserver(self, "integrateTeamHuntView:refresh")
    unregisterScriptObserver(self, "integrateTeamHuntView:refreshTask")
    if self.scheduler then
        self:getScheduler():unscheduleScriptEntry(self.scheduler)
    end
end

-- 点击信息
function integrateTeamHuntView:onClickBtnInfo( )
    local params = {}
    params.title = getLang("102271")
    -- 6912011=没人知道这个怪物从何而来，以往所有看到它的人全部都死了，而如今它再次降临，威斯特法罗大陆的狩猎人开始自发组织在一起，对抗怪物，保卫家园。
    params.info = getLang("6912011") 
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

-- 点击Tab0
function integrateTeamHuntView:onClickBtnTab0( )
    if self.tabIndex ~= 0 then
        self.tabIndex = 0
        self:refresh()
    end
end

-- 点击Tab1
function integrateTeamHuntView:onClickBtnTab1( )
    if self.tabIndex ~= 1 then
        self.tabIndex = 1
        self:refresh()
    end
end

-- 点击Tab2
function integrateTeamHuntView:onClickBtnTab2( )
    if self.tabIndex ~= 2 then
        self.tabIndex = 2
        self:refresh()
    end
end

-- 点击召唤
function integrateTeamHuntView:onClickBtnCall()
    local itemId = nil
    for i,v in ipairs(TeamHuntController.ItemArray or {}) do
        local tInfo= ToolController:call("getToolInfoByIdForLua", atoi(v))
        if tInfo and tInfo:call("getCNT") > 0 then
            itemId = v
        end
    end

    if itemId then
        if (not GlobalData:call("getPlayerInfo"):call("isInAlliance")) or FunBuildController:call("getMaxLvBuildByType", FUN_BUILD_HALLOFHERO) <= 0 then
            LuaController:flyHint("", "", getLang("6912028"))   --6912028=建造战争大厅且加入联盟后可参与
        end
        
        PopupViewController:call("forceClearAll", true)
        -- 使用道具
        WorldController:call("getInstance"):setProperty("openAddmonsterId", atoi(itemId))
        local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
        local selfIndex = WorldController:call("getIndexByPoint", selfPoint)
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            if PlayerInfoController:getSelfServerId() == PlayerInfoController:getCurrentServerId() then
                local lastInputX = WorldController:call("getInstance"):getProperty("lastInputX")
                if lastInputX ~= -1 then
                    selfPoint.x = lastInputX
                else
                    selfPoint.x = atoi(UIComponent:call("getInstance"):call("getXCoord"))
                end

                local lastInputY = WorldController:call("getInstance"):getProperty("lastInputY")
                if lastInputY ~= -1 then
                    selfPoint.y = lastInputY
                else
                    selfPoint.y = atoi(UIComponent:call("getInstance"):call("getYCoord"))
                end
            end
            WorldController:call("getInstance"):setProperty("addMonsterPoint", WorldController:call("getIndexByPoint", selfPoint))
            WorldMapView:call("gotoTilePoint", selfPoint)
            CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
        else
            WorldController:call("getInstance"):setProperty("addMonsterPoint", -1)
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, selfIndex)
        end
    end
end

return integrateTeamHuntView