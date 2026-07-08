local KillBoxController = class("KillBoxController")
local KillBoxInstance = nil

local KillBoxInstance = KillBoxInstance or nil
function KillBoxController.getInstance()
	if KillBoxInstance == nil then
		KillBoxInstance = KillBoxController.new()
	end
	return KillBoxInstance
end

function KillBoxController:ctor()
	self.m_id = "57722"
end

-- 必须实现的函数，按钮显示
function KillBoxController:checkOpen()
    local serverType = PlayerInfoController:getServerType()
    if serverType ~= ServerType.SERVER_NORMAL 
    and serverType ~= ServerType.SERVER_TEST
    and serverType ~= ServerType.SERVER_INNER_TEST 
    and serverType ~= ServerType.SERVER_GREEN 
    and serverType ~= ServerType.SERVER_GREEN_TEST then
        return false
    end
    if CCCommonUtilsForLua:isFunOpenByKey("kill_enemy_chest") and ActivityController.getInstance():isActivityOpenWithTime(self.m_id) then
        return true
    end
    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function KillBoxController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function KillBoxController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.KillBox.KillBoxView"):create(self.m_id, viewSize)
    return view
end

-- 必须实现的函数：名字
function KillBoxController:getObjName()
    return getLang("52689910")
end

-- 必须实现的函数:图片
function KillBoxController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "KillBox_face")
    local icon = "KillBox_icon.png"
	local scale = 1
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setPosition(-5,0)
		tpic:setScale(scale)
    end
    return tpic
end

function KillBoxController:getRedDotNum()
    if not self.m_boxCount then
        self.m_boxCount = {
            num = 0
        }
    end
    if self.m_boxCount.num == 0 then
        if self.m_data and self.m_data.chestCount then
            self.m_boxCount.num = tonumber(self.m_data.chestCount)
        elseif not self.isReqest then
            self.isReqest = true
            self:reqInfoData()
        end
    end
    return self.m_boxCount.num
end

function KillBoxController:isOpen()

end

function KillBoxController:getStrArray()
	if self.xmlData then
		return self.xmlData
	end
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57667", "para1")
    self.xmlData = string.split(para1,"|")
	return self.xmlData
end

function KillBoxController:reqInfoData()
    utils.requestServer('killEnemyChest.data', nil, nil, function ( tbl )
		self:setInfoData(tbl)
        CCSafeNotificationCenter:postNotification("KillBoxController:reqInfoData")
    end ,nil)
end

function KillBoxController:setInfoData(tbl)
    self.m_data = tbl
    self.m_boxCount.num = tonumber(self.m_data.chestCount)

    if not self.m_rewards and tbl.rewardIds then
        self.m_rewards = {}
        local list = {}
        for i, v in ipairs(tbl.rewardIds) do
            table.insert(list, v.rewardId)
        end
        GlobalData:call("shared"):call("requestMultiRewardData", list)
    end
    self.m_boxInfo = {
        index = 0,
        chestCount = 0
    }
	if tonumber(tbl.chestCount) <= 0 then
        return
    end
    self.m_boxInfo.chestCount = tonumber(tbl.chestCount)
    self.m_boxInfo.index = tonumber(tbl.chestQuality)
    self.m_boxInfo.usedPolishCount = tonumber(tbl.usedPolishCount)
    self.m_boxInfo.initPolishCount = tonumber(tbl.initPolishCount)
    self.m_boxInfo.polishCount = tonumber(tbl.polishCount)
    self.m_boxInfo.totalCell = self.m_boxInfo.usedPolishCount + self.m_boxInfo.polishCount
    self.m_boxInfo.append = self.m_boxInfo.totalCell - self.m_boxInfo.initPolishCount
    self.m_boxInfo.currentIndex = self.m_boxInfo.totalCell - self.m_boxInfo.polishCount + 1
    self.m_boxInfo.canOpen = tbl.canOpen ~= "0"
    self.m_boxInfo.AllCell = self.m_boxInfo.initPolishCount + 2
end

function KillBoxController:getRewardIdByIndex(index)
    return self.m_data.rewardIds[index].rewardId
end

function KillBoxController:getRewardById(id)
    if not self.m_rewards then
        return {}
    end
    if self.m_rewards[id] then
        return self.m_rewards[id]
    end
    local reward = GlobalData:call("getCachedRewardData", id)
    if reward then
        self.m_rewards[id] = arrayToLuaTable(reward)
        return self.m_rewards[id]
    else
        GlobalData:call("requestRewardData", id)
    end
    return {}
end

function KillBoxController:getPolishTasks()
    if not self.m_data then
        return {}
    end
    return self.m_data.polishTasks
end

function KillBoxController:getChestsTasks()
    if not self.m_data then
        return {}
    end
    return self.m_data.chestsTasks[1]
end

function KillBoxController:getBoxInfo()
    return self.m_boxInfo
end

function KillBoxController:reqPolish()
    utils.requestServer('killEnemyChest.polish', nil, nil, function ( tbl )
        local isUpgrade = false
        if self.m_boxInfo.index < tonumber(tbl.chestQuality) then
            isUpgrade = true
        end
        self:setInfoData(tbl)
        self.m_boxInfo.isUpgrade = isUpgrade
		CCSafeNotificationCenter:postNotification("KillBoxController:reqPolish")
    end ,nil)
end

function KillBoxController:reqOpenBox()
    utils.requestServer('killEnemyChest.open', nil, nil, function ( tbl )
        self:setInfoData(tbl)
        self.m_boxInfo.rewardArr = tbl.rewardArr
        if tbl.rewardArr then
            GCMRewardController:call("getInstance"):call("retReward2", luaTableToArray(tbl.rewardArr), false)
        end
		CCSafeNotificationCenter:postNotification("KillBoxController:reqOpenBox")

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("KillBox"), "1")
        CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
    end ,nil)
end

function KillBoxController:getLordTaskConfig()
    -- 任务表
    if not self.m_lord_task_cfg then
        local cfg = luaXmlController:getGroupByKey('kill_enemy_chest_task')
        if cfg then
            self.m_lord_task_cfg = cfg
        else
            self.m_lord_task_cfg = {}
        end
        -- self.m_lord_task_cfg = {}
        -- local temp = {
        --     id="56027301",
        --     dialogId="52247327",
        --     task_go_type="8",
        --     task_go="57473",
        --     task_type="54",
        --     target_num="10000"
        -- }
        -- table.insert(self.m_lord_task_cfg, temp)
        -- temp = {
        --     id="56027302",
        --     dialogId="52247327",
        --     task_go_type="1",
        --     task_go="411000",
        --     task_type="10",
        --     target_num="20"
        -- }
        -- table.insert(self.m_lord_task_cfg, temp)
        -- temp = {
        --     id="56027303",
        --     dialogId="52247327",
        --     task_go_type="7",
        --     task_go="12",
        --     task_type="71",
        --     target_num="1000"
        -- }
        -- table.insert(self.m_lord_task_cfg, temp)
        -- temp = {
        --     id="56027304",
        --     dialogId="52247327",
        --     task_go_type="3",
        --     task_go="4",
        --     task_type="69",
        --     target_num="100"
        -- }
        -- table.insert(self.m_lord_task_cfg, temp)
    end
    return self.m_lord_task_cfg
end

function KillBoxController:getTaskConfigById(id)
    local data = self:getLordTaskConfig()
    for i, v in pairs(data) do
        if v.id == id then
            return v
        end
    end
end

function KillBoxController:getTaskConfigByDailogId(id)
    local data = self:getLordTaskConfig()
    for i, v in pairs(data) do
        if v.dialogId == id then
            return v
        end
    end
end

function KillBoxController:flyBox(data)
    if not self.m_boxCount then
        self.m_boxCount = {
            chestNum = 0
        }
    end
    self.m_boxCount.num = tonumber(data.chestNum)

    CCLoadSprite:call("loadDynamicResourceByName", "KillBox_face")
    local winSize = getWinSize()
    local startX = winSize.width*8/10
    local startY = winSize.height/4

    local root = cc.Node:create()
    local sp = CCLoadSprite:createSprite("KillBox_zhounianshadibaoxiang11.png")
    root:addChild(sp)
    local topLayer = SceneController:call("getCurrentLayerByLevel", LEVEL_POPUP)
    root:setPosition(cc.p(startX, startY))
    topLayer:addChild(root)

    local scale = 0.3
    local num = tonumber(data.num)
    if num <= 3 then
        scale = 0.3
    elseif num > 3 and num <= 8 then
        scale = 0.45
    elseif num > 8 then
        scale = 0.6
    end
    sp:setScale(scale)

    local endX = winSize.width/3
    local endY = winSize.height/14
    local jump_height = 50
    if GlobalDataCtr.checkIsGreenServer() then
        endX = winSize.width*9/10
        endY = winSize.height*4/5
        jump_height = 250
    end

    -- root:runAction(cc.Sequence:create(cc.MoveTo:create(1, cc.p(endX, endY)), cc.CallFunc:create(function (  )
    --     root:removeFromParent()
    -- end)))
    local action1 = cc.JumpTo:create(1, cc.p(endX, endY), jump_height, 1)
    local action2 = cc.ScaleTo:create(1, 0.2)
    local spwan = cc.Spawn:create(action1, action2) 
    root:runAction(cc.Sequence:create(spwan, cc.CallFunc:create(function (  )
        root:removeFromParent()
    end)))
end

function KillBoxController:saveRedPoint()
    local act = ActivityController:call("getActObj", tostring(self.m_id))
    local endTime = 0
	if act then
		endTime = act:getProperty("endTime")
	end
    local key = "KILL_BOX_RED_POINT_SAVE_" .. endTime
    CCUserDefault:sharedUserDefault():setStringForKey(key, "over")
end

function KillBoxController:checkRedPoint()
    local act = ActivityController:call("getActObj", tostring(self.m_id))
    local endTime = 0
	if act then
		endTime = act:getProperty("endTime")
	end
    local key = "KILL_BOX_RED_POINT_SAVE_" .. endTime
    local idstr = CCUserDefault:sharedUserDefault():getStringForKey(key,"")
    return idstr == "over"
end

return KillBoxController