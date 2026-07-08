function isEmptyTable(t)
    if type(t) ~= "table" then 
        return true 
    end
    return next(t) == nil
end

local Net_data = {
	level = 1,
	isLock = false,
	skill = {
		{
			id = "60258551",
			level = 1,
		},
		{
			id = "60258552",
			level = 1,
		}
	},
	showUnlockAnimation = true
}

local Skill_data = {
	["60258551"] = {
		item = "36013114",
		itemNum = 1,
		power = 1,
		level = 1,
		effect = "1011",
		effectValue = "1",
		name = "140375",
	},
	["60258552"] = {
		item = "36013657",
		itemNum = 1,
		power = 1,
		level = 1,
		effect = "1011",
		effectValue = "1",
		name = "102271",
	},
}

local Soldier_data = {
	item = "36013476",
	itemNum = 1,
	power = 1,
	level = 1,
	effect = {
		"1011", 
		"1012",
	},
	effectValue = {1, 1},
	army_type = "2",
}

local SoldierTrainingController = class("SoldierTrainingController")

local SoldierTrainingInstance = nil

function SoldierTrainingController.getInstance()
	if SoldierTrainingInstance == nil then
		SoldierTrainingInstance = SoldierTrainingController.new()
	end
	return SoldierTrainingInstance
end

function SoldierTrainingController:ctor()
    local a = 1
end

function SoldierTrainingController:purge()
    SoldierTrainingInstance = nil
end

function SoldierTrainingController:isHaveData()
	return self.m_data ~= nil
end

function SoldierTrainingController:getSkillLevelSize(lv)
	local LEVEL_SIZE = 5
	local level = tonumber(lv) % LEVEL_SIZE
	return math.floor(lv/LEVEL_SIZE) + 1, level
end

--- 读表 ---------------------------------------------------

function SoldierTrainingController:getDataById(id)
	if self.m_data then
		return self.m_data[id]
	end
	return Net_data
end

function SoldierTrainingController:getArmySkillDataById(id)
	if self.m_armySkillData then
		return self.m_armySkillData[id]
	end
	local xmlData = CCCommonUtilsForLua:getGroupByKey("new_army_skill")
	if not xmlData or isEmptyTable(xmlData) then
		return nil
	end
	self.m_armySkillData = {}
    for _, v in pairs(xmlData) do
		local temp = {
			id = v.armyid,
			dialog = v.dialog,
			config = v
		}
		self.m_armySkillData[v.armyid] = temp
		local array = string.split(v.unlock, ";")
		temp.unlock = {
			item = array[1],
			itemNum = tonumber(array[2]),
		}
	end
	return self.m_armySkillData[id]
end

function SoldierTrainingController:getSoldierData(id, level)
	if level <= 0 then
		level = 1
	end
	level = tostring(level)

	if self.m_configSoldier then
		return self.m_configSoldier[id][level]
	end
	local xmlData = CCCommonUtilsForLua:getGroupByKey("new_army_level")
	if not xmlData or isEmptyTable(xmlData) then
		return Soldier_data
	end
	self.m_configSoldier = {}
	for _, v in pairs(xmlData) do
		if not self.m_configSoldier[v.armyid] then
			self.m_configSoldier[v.armyid] = {}
		end
		if v.level ~= "0" then
			local temp = {
				item = v.item,
				itemNum = v.num,
				power = v.power,
				level = v.level,
				army_type = v.army_type,
			}
			local array = string.split(v.effect, ";")
			temp.effect = array
			array = string.split(v.value, ";")
			temp.effectValue = array
			self.m_configSoldier[v.armyid][v.level] = temp
		end
	end
	return self.m_configSoldier[id][level]
end

function SoldierTrainingController:getSkillData(id)
    if self.m_configSkill then
		return self.m_configSkill[id]
	end
	local xmlData = CCCommonUtilsForLua:getGroupByKey("new_army_skill_up")
	if not xmlData or isEmptyTable(xmlData) then
		return Skill_data[id]
	end
	self:initSkillData()
	return self.m_configSkill[id]
end

function SoldierTrainingController:initSkillData()
	if self.m_configSkill then
		return
	end
	local xmlData = CCCommonUtilsForLua:getGroupByKey("new_army_skill_up")
	if not xmlData or isEmptyTable(xmlData) then
		return 
	end
	self.m_configSkill = {}
	for _, v in pairs(xmlData) do
		if not self.m_configSkill[v.id] then
			self.m_configSkill[v.id] = {}
		end
		local temp = {
			item = v.item,
			itemNum = v.num,
			power = v.power,
			level = tonumber(v.level),
			effect = v.effect,
			effectValue = v.value,
			id = v.id,
			skill_id = v.skill_id,
			skill_type = v.skill_type,
			armyid = v.armyid,
			name = v.name,
			dialog = v.dialog,
		}
		self.m_configSkill[v.id] = temp
	end
end

function SoldierTrainingController:getSkillDataByLevel(id, level)
	local data = self:getSkillData(id)
	if not data then
		return nil
	end
	local skill_id = data.skill_id
	local skill_type = data.skill_type
	for _, v in pairs(self.m_configSkill) do
		if v.skill_id == skill_id and v.skill_type == skill_type and v.level == level then
			return v
		end
	end
end

function SoldierTrainingController:getSkillUnlockData(id)
	local data = self:getArmySkillDataById(id)
	if not data then
		return {
			item = "36013921",
			itemNum = 10,
		}
	end
	return data.unlock
end

function SoldierTrainingController:getSkillTypeAllData(configId)
	local data = self:getSkillData(configId)
	if self.m_skillTypeData then
		return self.m_skillTypeData[data.skill_id][data.skill_type]
	end
	self.m_skillTypeData = {}
	for key, value in pairs(self.m_configSkill) do
		if not self.m_skillTypeData[value.skill_id] then
			self.m_skillTypeData[value.skill_id] = {}
		end
		if not self.m_skillTypeData[value.skill_id][value.skill_type] then
			self.m_skillTypeData[value.skill_id][value.skill_type] = {}
		end
		table.insert(self.m_skillTypeData[value.skill_id][value.skill_type], value)
	end
	for key, value in pairs(self.m_skillTypeData) do
		for key2, value2 in pairs(value) do
			table.sort(value2, function(a, b)
				return a.level < b.level
			end)
		end
	end
	return self.m_skillTypeData[data.skill_id][data.skill_type]
end

function SoldierTrainingController:setView(view)
	self.m_view = view
end

function SoldierTrainingController:getView()
	return self.m_view
end

function SoldierTrainingController:getSkillIdByArmyId(armyId)
	self:initSkillData()
	for key, value in pairs(self.m_configSkill) do
		if value.armyid == armyId then
			return value
		end
	end
end

--- 请求 ---------------------------------------------------

function SoldierTrainingController:reqData()
	 utils.requestServer('soldierLevelUp.getView', nil, nil, function ( tbl )
		if tbl and tbl.array then
			self.m_data = {}
			for key, value in ipairs(tbl.array) do
				local temp = {
					level = tonumber(value.level),
					id = value.armyId,
					isLock = true,
				}
				if value.skills and not isEmptyTable(value.skills) then
					local skill = {}
					for _, v in pairs(value.skills) do
						local tempSkill = {
							id = v.configId,
							level = self:getSkillData(v.configId).level,
							armyId = value.armyId,
						}
						table.insert(skill, tempSkill)
					end
					temp.skill = skill
					temp.isLock = false
				end
				self.m_data[value.armyId] = temp
			end
			CCSafeNotificationCenter:postNotification("SoldierTrainingView_getData_callback")
		end
    end)
end

function SoldierTrainingController:reqUnlockSkill(armyId)
	local params = {
        {"armyId", CCInteger:create(tonumber(armyId))},
    }
	 utils.requestServer('soldierLevelUp.unlock', params, nil, function ( tbl )
        if tbl and tbl.armyId then
			self.m_data[tbl.armyId].isLock = false
			local skill = {}
			for _, v in pairs(tbl.skills) do
				local tempSkill = {
					id = v.configId,
					level = self:getSkillData(v.configId).level,
				}
				table.insert(skill, tempSkill)
			end
			self.m_data[tbl.armyId].skill = skill
			CCSafeNotificationCenter:postNotification("SoldierTrainingView_getUnlock_callback")
		end
    end)
end

function SoldierTrainingController:reqSoldierLevelUp(armyId)
	local params = {
        {"armyId", CCInteger:create(tonumber(armyId))},
    }
	utils.requestServer('soldierLevelUp.levelUp', params, nil, function ( tbl )
		if tbl and tbl.level then
			self.m_data[armyId].level = tonumber(tbl.level)
			CCSafeNotificationCenter:postNotification("SoldierTrainingView_getSoldierLevelUp_callback")
		end
    end)
end

function SoldierTrainingController:reqSkillLevelUp(configId, armyId, index)
	local params = {
        {"configId", CCString:create(configId)},
    }
	 utils.requestServer('soldierLevelUp.skillUp', params, nil, function ( tbl )
		if tbl and tbl.configId then
			local data = self.m_data[armyId]
			if data then
				data.skill[index].id = tbl.configId
				data.skill[index].level = self:getSkillData(tbl.configId).level
			end
			CCSafeNotificationCenter:postNotification("SoldierTrainingView_getSkillLevelUp_callback", CCInteger:create(index))
		end
    end)
end

--- 辅助 ---------------------------------------------------

function SoldierTrainingController:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

return SoldierTrainingController