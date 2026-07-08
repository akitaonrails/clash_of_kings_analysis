-- @Author: suhongping
-- @Date: 2021-06-01 16:16:52
-- 暗夜军处理类
local NCArmyController = class("NCArmyController")

local s_intance = nil

function NCArmyController.getInstance()
    if not s_intance then
        s_intance = NCArmyController.new()
    end

    return s_intance
end

function NCArmyController:ctor()
    --强化道具
    self.strenItemId = ""
    --强化道具增长量
    self.strenBaseAdd = 1
    --玩家今日已强化次数
    self.count = 0
    --祝福buff
    self.blessBuffId = ""
    --祝福buff数值
    self.blessBuffValue = 0
    --剩余祝福次数
    self.blessCount = 0
    --最多可祝福的次数
    self.blessTotal = 0
    --祝福所需金币
    self.blessCost = 0
    --技能列表
    self.skillInfos = {}
    --永夜兵
    self.nightArmys = {}
    --技能map
    self.uuid2skill = {}
end

function NCArmyController:updateBase(data)
    if data.strenItemId then
        self.strenItemId = data.strenItemId
    end

    if data.strenBaseAdd then
        self.strenBaseAdd = atoi(data.strenBaseAdd)
    end

    if data.count then
        self.count = atoi(data.count)
    end

    if data.blessBuffId then
        self.blessBuffId = data.blessBuffId
    end

    if data.blessBuffValue then
        self.blessBuffValue = atoi(data.blessBuffValue)
    end

    if data.blessCount then
        self.blessCount = atoi(data.blessCount)
    end

    if data.blessTotal then
        self.blessTotal = atoi(data.blessTotal)
    end

    if data.blessCost then
        self.blessCost = atoi(data.blessCost)
    end

    if data.skillInfos then
        self:parse(data.skillInfos)
    end
end

function NCArmyController:parse(skillInfos)
    self.nightArmys = {}
    self.skillInfos = {}
    self.uuid2skill = {}

    local allMap = {}
    for _, data in ipairs(skillInfos) do
        data.skillId = tostring(atoi(data.skillId) + atoi(data.level))
        local armyId = data.armyId
        allMap[armyId] = allMap[armyId] or {}
        table.insert(allMap[armyId], data)
        self.uuid2skill[data.uuid] = data
    end

    for armyId, skillArr in ipairs4ScatteredT(allMap) do
        table.insert(self.nightArmys, armyId)
        table.insert(self.skillInfos, skillArr)
    end

    self:getBuildingMaxLv()
end

function NCArmyController:getNightArmys()
    return self.nightArmys
end 

function NCArmyController:getSkillInfos()
    return self.skillInfos
end

function NCArmyController:getSkillByUuid(uuid)
    return self.uuid2skill[uuid] or {}
end

function NCArmyController:getBuildingMaxLv()
    local buildInfo = FunBuildController:call("getFunbuildForLua", 451000201)
    self.buildStrenMaxLevel = buildInfo:getProperty("para1")
end

function NCArmyController:updateSkill(data)
    self.count = atoi(data.count)
    self.blessBuffId = data.blessBuffId or ""
    self.blessBuffValue = atoi(data.blessBuffValue)

    local skill = self.uuid2skill[data.uuid]
    if skill then
        skill.skillId = tostring(atoi(data.skillId) + atoi(data.level))
        skill.level = data.level
        skill.exp = data.exp
    end
end

function NCArmyController:isSkillExist(skillId)
	local id = CCCommonUtilsForLua:getPropByIdGroup('p6_arms', tostring(skillId) , "id")
	return id ~= ""
end

function NCArmyController:getStrenType(uuid)
    local strenType = StrenType.normal

    if self.uuid2skill[uuid] then
        local skillLv = atoi(self.uuid2skill[uuid].level)
        local skillId = self.uuid2skill[uuid].skillId
        local maxLv = atoi(CCCommonUtilsForLua:getPropByIdGroup("p6_arms", tostring(skillId), "max_lv"))
        if skillLv == maxLv or self:isSkillExist(atoi(skillId) + 1) == false then
            strenType = StrenType.TopMax
        elseif skillLv >= self.buildStrenMaxLevel then
            strenType = StrenType.tempMax
        end
    end
    
    return strenType 
end

function NCArmyController:getStrenCost(skillId)
    local itemNum = CCCommonUtilsForLua:call("getPropByIdGroup", "p6_arms", skillId, "item")
    return atoi(itemNum) + self.count * self.strenBaseAdd
end

--请求暗夜军团技能强化信息
function NCArmyController:reqStrenData()
    utils.requestServer("strengthen.night_info",
        nil, nil,
        function(data)
            dump(data, "NCArmyController:reqData")
            self:updateBase(data)
            CCSafeNotificationCenter:postNotification("msg.nightcity.strenData")
        end)
end

--暗夜军团技能升级
function NCArmyController:upgrade(uuid)
    utils.requestServer("strengthen.night_upgrade",
    {
        {"uuid", CCString:create(uuid)}
    }, nil,
        function(data)
            dump(data, "NCArmyController:upgrade")
            self:updateSkill(data)
            CCSafeNotificationCenter:postNotification("msg.nightcity.skillUp")
        end)
end

--暗夜军团技能祝福buff
function NCArmyController:bless()
    utils.requestServer("strengthen.night_bless",
        nil, nil,
        function(data)
            dump(data, "NCArmyController:bless")
            self:updateBase(data)
            CCSafeNotificationCenter:postNotification("msg.nightcity.bless")
        end)
end

function NCArmyController:purge()
    s_intance = nil
end

return NCArmyController