

NewAllianceBossController = class("NewAllianceBossController")

_NewAllianceBossController = _NewAllianceBossController or nil

function NewAllianceBossController.getInstance ()
	if not _NewAllianceBossController then
		_NewAllianceBossController = NewAllianceBossController.new()
	end
	return _NewAllianceBossController
end

function NewAllianceBossController:ctor ()
	MyPrint('NewAllianceBossController:ctor')
    CCLoadSprite:call("loadDynamicResourceByName", "NewAllianceBoss_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NewAllianceBoss1_face")
    
    self.activityId = "57758"
	local NewAllianceBossCmd = require('game.allianceBossNew.NewAllianceBossCmd')
    
    self.m_NewAllianceBossCmd = NewAllianceBossCmd:create()




end

-- 必须实现的函数：名字
function NewAllianceBossController:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")
    if objName then
        return getLang(objName)
    else
        return self.activityId ..''
    end
end

-- 必须实现的函数:图片
function NewAllianceBossController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "NewAllianceBoss_face")
     CCLoadSprite:call("loadDynamicResourceByName", "NewAllianceBoss_face1")

    
    local icon = "lianmeng_icon_rukou.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
		tpic:setScale(scale)
    end
    return tpic
end

-- 必须实现的函数，创建对应页面
function NewAllianceBossController:createView(viewSize)
    local view = Drequire("game.allianceBossNew.NewAllianceBossActView"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function NewAllianceBossController:getTipsCount()
    return 0
end

-- 必须实现的函数，按钮显示
function NewAllianceBossController:checkOpen()
    if not CCCommonUtilsForLua:isFunOpenByKey("alliance_new_boss") then 
        return false
    end
    local open = ActivityController.getInstance():isActivityOpenWithTime(self.activityId)
    return open
end

function NewAllianceBossController:getCmdManager()
    -- pet cmd
    return self.m_NewAllianceBossCmd
end

function NewAllianceBossController:isAllianceLeader() 
    local isAllianceLeader = false
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo and playerInfo:call("isInAlliance") then
        local allianceInfo = playerInfo:getProperty("allianceInfo")
        if allianceInfo then
            local rank = allianceInfo:getProperty("rank")
            if rank == 5 or rank == 4 then -- r5是联盟盟主
                isAllianceLeader = true
            end
        end
    end
    return isAllianceLeader
end

function NewAllianceBossController:getBossConfigById(id)
    if table.isNilOrEmpty(self.bossConfig)  then
        self.bossConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_new_boss")
        for k,v in pairs(xmlData) do
            self.bossConfig[v.id] = v
          
        end
    end

    return  self.bossConfig[id] or {}

end

function NewAllianceBossController:getTerritoryConfig()
    if table.isNilOrEmpty(self.territoryConfig)  then
        self.territoryConfig = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey("territory_new_boss")
        for k,v in pairs(xmlData) do
            self.territoryConfig[v.id] = v
          
        end
    end
    return  self.territoryConfig or {}

end
function NewAllianceBossController:territoryConfigById(id)
    self:getTerritoryConfig()
    return  self.territoryConfig[id] or {}
end

function NewAllianceBossController:territoryConfigByIndex(index)
    self:getTerritoryConfig()
    local cf = {}
    for k,v in pairs(self.territoryConfig) do
       if tonumber(v.index) == index then
            cf = v
            break
       end
   
    end

    return  cf
end

function NewAllianceBossController:territoryConfigByBossId(bossId)
    self:getTerritoryConfig()
    local cf = {}
    for k,v in pairs(self.territoryConfig) do
       if tonumber(v.boss_id) == tonumber(bossId) then
            cf = v
            break
       end
   
    end

    return  cf
end

function NewAllianceBossController:checkIcon()
    self:tryCreateIcon()
    if  self.m_newAllianceBossSummon then
        self.m_newAllianceBossSummon:reqSkyCampWar()
    end
    
end

function NewAllianceBossController:getIconConfig()
    return {iconName = "game.allianceBossNew.NewAllianceBossWarMassIcon", iconType = 7, order = 2, scene = 'rightDown'}
end

function NewAllianceBossController:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function NewAllianceBossController:tryShowIcon( isShow )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "visibility",
    visible=isShow}) 
end

function NewAllianceBossController:tryDestroyIcon(  )
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(),eventType = "destroy"}) 
end


return NewAllianceBossController