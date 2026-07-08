----------------------------
-- ActivityPowerAddTaskDlgCell
-- 战力提升：推荐实力弹窗 CELL
-- 注意：本 CELL 不做数据计算，只根据传入字段直接赋值
----------------------------

local ActivityPowerAddTaskDlgCell = class(
    "ActivityPowerAddTaskDlgCell",
    function()
        return cc.TableViewCell:create()
    end
)

ActivityPowerAddTaskDlgCell.__index = ActivityPowerAddTaskDlgCell

function ActivityPowerAddTaskDlgCell.create()
    local cell = ActivityPowerAddTaskDlgCell.new()
    Drequire("game.activity.ActivityPowerAdd.ActivityPowerAddTaskDlgCell_ui"):create(cell, 1)
    return cell
end

function ActivityPowerAddTaskDlgCell:refreshCell(data, idx)
    self.data = data or {}

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    self.m_isLock = false
    local buildIdTemp = ""
    local power = nil
    local iconName = "c3_kong.png"
    if data.id == "60087202" then --城堡
        buildIdTemp = 400000
        iconName = "icon_powerAdd_shengjixianzhu.png"
        power = playerInfo:getProperty("buildingPower")
    elseif data.id == "60087203" then --步兵营
        buildIdTemp = 423000
        iconName = "icon_powerAdd_xunlianshibing.png"
        power = playerInfo:call("getAttributeByKey", "power_troops")
    elseif data.id == "60087204" then --学院
        buildIdTemp = 403000
        iconName = "icon_powerAdd_yanjiukeji.png"
        power = playerInfo:getProperty("sciencePower")
    elseif data.id == "60087205" then --战争堡垒
        buildIdTemp = 416000
        iconName = "icon_powerAdd_zhizaoxianjing.png"
        power = playerInfo:getProperty("fortPower")
    elseif data.id == "60087206" then --铁匠铺
        buildIdTemp = 429000
        iconName = "icon_powerAdd_dazaozhuangbei.png"
        power = playerInfo:getProperty("equipPower")
    elseif data.id == "60087201" then --领主页
        iconName = "icon_powerAdd_yishengdengji.png"
        power = playerInfo:getProperty("playerPower")
    end

    self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("loadResource", iconName))

    if buildIdTemp ~= "" then
        local buildId = FunBuildController:call("getMaxLvBuildByType", buildIdTemp)
        if buildId <= 0 then
            self.m_isLock = true
        end
    end

    if self.ui and self.ui.m_lblTask then
        self.ui.m_lblTask:setString(getLang(data.name))
    end

    --向上取整
    local finalValue = atoi(string.format("%d", power))
    if math.abs(finalValue-power)<0.001 then
        finalValue = power
    else
        finalValue = math.ceil(power)
    end
    if self.ui and self.ui.m_lblPower then
        self.ui.m_lblPower:setString(CC_CMDITOA(finalValue))
    end

    -- 右侧：前往 / 锁图标 互斥显示
    if self.ui then
        if self.ui.m_nodeGo then
            self.ui.m_nodeGo:setVisible(not self.m_isLock)
        end
        if self.ui.m_nodeLock then
            self.ui.m_nodeLock:setVisible(self.m_isLock)
        end
    end
end

-- 前往按钮点击（仅占位，不做数据处理）
function ActivityPowerAddTaskDlgCell:onBtnGoClick()
	-- PopupViewController:call("removeAllPopupView")
    -- 逻辑由外部视图处理（若需要）
	if SceneController:call("getCurrentSceneId") == SCENE_ID_MAIN then
		self:openBuildingView(self.data.id)
	end
end

function ActivityPowerAddTaskDlgCell:onBtnLockClick()
    local taskId = self.data.id
    if taskId == "60087202" then --城堡
        local buildId = FunBuildController:call("getMaxLvBuildByType", 400000)
        if buildId == 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            im:call("setUnMoveScence", false)
            im:call("onMoveToPosAndOpenCreate", 400000, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087203" then --步兵营
        local buildId = FunBuildController:call("getMaxLvBuildByType", 423000)
        if buildId == 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            im:call("setUnMoveScence", false)
            im:call("onMoveToPosAndOpenCreate", 423000, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087204" then --学院
        local buildId = FunBuildController:call("getMaxLvBuildByType", 403000)
        if buildId == 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            im:call("setUnMoveScence", false)
            im:call("onMoveToPosAndOpenCreate", 403000, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087205" then --战争堡垒
        local buildId = FunBuildController:call("getMaxLvBuildByType", 416000)
        if buildId == 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            im:call("setUnMoveScence", false)
            im:call("onMoveToPosAndOpenCreate", 416000, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087206" then --铁匠铺
        local buildId = FunBuildController:call("getMaxLvBuildByType", 429000)
        if buildId == 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            im:call("setUnMoveScence", false)
            im:call("onMoveToPosAndOpenCreate", 429000, true)
            PopupViewController:call("removeAllPopupView")
        end
    else
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("53152919"))
    end
end

function ActivityPowerAddTaskDlgCell:openBuildingView(taskId)
    local totalPower = GlobalData:call("getPlayerInfo"):call("getTotalPower")
    if taskId == "60087201" then --领主页
        -- local dict = CCDictionary:create()
        -- dict:setObject(CCString:create("RoleInfoView_WithType"), "name")
        -- dict:setObject(CCInteger:create(1), "type")
        -- LuaController:call("openPopViewInLua", dict)

        LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 1, power = totalPower})

        local dict = CCDictionary:create()
	    dict:setObject(CCString:create("GeneralsPopupView"), "name")
	    dict:setObject(CCString:create(""), "uid")
		LuaController:call("openPopViewInLua", dict)
    elseif taskId == "60087202" then --城堡
        local buildId = FunBuildController:call("getMaxLvBuildByType", 400000)
        if buildId > 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 3, power = totalPower})

            im:call("setUnMoveScence", false)
            im:call("onMoveToBuildAndPlay", buildId, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087203" then --步兵营
        local buildId = FunBuildController:call("getMaxLvBuildByType", 423000)
        if buildId > 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 4, power = totalPower})

            im:call("setUnMoveScence", false)
            im:call("onMoveToBuildAndPlay", buildId, true)
            PopupViewController:call("removeAllPopupView")
        end
    elseif taskId == "60087204" then --学院
        local buildId = FunBuildController:call("getMaxLvBuildByType", 403000)
        if buildId > 0 then
            LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 5, power = totalPower})

            local dict = CCDictionary:create() 
            dict:setObject(CCString:create("ScienceListView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
    elseif taskId == "60087205" then --战争堡垒
        local buildId = FunBuildController:call("getMaxLvBuildByType", 416000)
        if buildId > 0 then
            local im = ImperialScene:call("getInstance")
            if im == nil then
                return false
            end

            LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 6, power = totalPower})

            im:call("setUnMoveScence", false)
            im:call("onMoveToBuildAndPlay", buildId, true)
            PopupViewController:call("removeAllPopupView")
        end 
    elseif taskId == "60087206" then --铁匠铺
        local buildId = FunBuildController:call("getMaxLvBuildByType", 429000)
        if buildId > 0 then
            local forgeControl = require('game.equipment.newUI.forge.EquipForgeController'):getInstance()
            if forgeControl:isOpen() then
                LogController:postEventLog("BI_ACT_POWER_ADD_GO", {uid=PlayerInfoController:getUid(), time=getTimeStamp(), type = 2, power = totalPower})
                forgeControl:openMainView()
            end
        end
    end
    CCSafeNotificationCenter:postNotification("MsgActivityPowerAddCloseTaskDlg")
end

return ActivityPowerAddTaskDlgCell

