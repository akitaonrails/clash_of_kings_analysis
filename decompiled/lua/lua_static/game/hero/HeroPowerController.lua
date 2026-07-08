local HeroPowerController = class('HeroPowerController')
local instance = nil

function HeroPowerController:getInstance()
    if not instance then
        instance = HeroPowerController.new()
        instance:init()
    end
    return instance
end

function HeroPowerController:purge()
    instance = nil
end

function HeroPowerController:ctor()
    
end

function HeroPowerController:init()
    
end

function HeroPowerController:isOpenNewHeroView()
    local newHeroView = isFunOpenByKey("hero_optimization_power")
    return newHeroView
end

function HeroPowerController:getHeroTotalPower(heroId)
    local totalPower = 0
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if not heroInfo or not heroInfo.obtain then
        return totalPower
    end

    local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Single_Hero", "formulaIds")
    if summary_data == "" then
        return 0
    end
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local power4 = 0
    local power5 = 0
    local power6 = 0
    local summary_data_ids = string.split(summary_data, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_HeroBase" then --英雄基础战力
            local key = string.format("%d", heroInfo.level)
            power1 = HeroPowerController:getInstance():getHeroBasePower(heroId) 
        elseif value == "WithHero_Equip" then --英雄穿戴的装备基础总战力
            power2 = HeroPowerController:getInstance():getHeroEquipPower(heroId)
        elseif value == "WithHero_Suit" then --英雄穿戴的装备的套装属性总战力
            power3 = HeroPowerController:getHeroAllEquipSuitPower(heroId)
        elseif value == "WithHero_Gem" then --英雄穿戴的装备镶嵌的宝石总战力
            power4 = HeroPowerController:getHeroAllEquipGemPower(heroId)
        elseif value == "WithHero_TacticsBook" then --护身符战力
            power5 = HeroPowerController:getInstance():getHeroTacticsBookPower(heroId)
        elseif value == "WithHero_Badge" then --英雄护身符战力
            power6 = HeroPowerController:getInstance():getHeroBadgePower(heroInfo) 
        end
    end

    totalPower = power1 + power2 + power3 + power4 + power5 + power6
    return totalPower
end


--英雄基础战力（包含等级战力、技能战力）
function HeroPowerController:getHeroBasePower(heroId)
   
   local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "Single_HeroBase", "formulaIds")
    if summary_data == "" then
        return 0
    end
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    local power1 = 0
    local power2 = 0
    local summary_data_ids = string.split(summary_data, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "Single_HeroLv" then
            local key = string.format("%d", heroInfo.level)
            power1 = HeroPowerController:getHeroLevelPower(key) --英雄等级战力
        elseif value == "Single_HeroStar" then
            power2 = HeroPowerController:getHeroAllSkillPower(heroId) --英雄所有技能总战力
        end
    end
    
    local powerTotal = power1 + power2 --英雄等级战力 + 官职技能总战力
    return powerTotal
end

--英雄等级战力
function HeroPowerController:getHeroLevelPower(level)
    local summary = PowerCtrl:getInstance():getSummary("Single_HeroLv")
    local power = summary:summaryPower(tostring(level))
	return power
end

--获取英雄技能总战力
function HeroPowerController:getHeroAllSkillPower(heroId)
    local totalPower = 0
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
    if HeroStarSkillTreeCtl:isOpen(heroInfo.id) then --技能树
        totalPower = HeroPowerController:getInstance():getHeroBaseSkillPower(heroId) --英雄官职技能战力
    else
        if heroInfo.skill_show == nil or heroInfo.skill_show == "1" then --官职技能
            local baseData = heroInfo:getAllBaseSkillInfo()
            if baseData ~= nil then
                for k, v in ipairs(baseData) do
                    if v:isObtain() then --技能解锁了才计算
                        local skillInfo = v
                        local level = skillInfo:getLevel()
                        local skillId = skillInfo.id
                        totalPower = totalPower + HeroPowerController:getInstance():getHeroOneSkillPower(skillId, level)
                    end
                end
            end
        elseif heroInfo.skill_show == "2"  then --主动技能(不做统计)
            totalPower = self:getOldHeroOneSkillPower(heroInfo)
        end
    end
    
    return totalPower
end

--老英雄技能（如爱神、战锤的技能）
function HeroPowerController:getOldHeroOneSkillPower(heroInfo)
    local power = 0
	local data = CCCommonUtilsForLua:getGroupByKey("general_skill")
	local skillTable = HeroManager.getHeroSkillInfo()
	local m_data = {}

	-- 判断英雄最大等级以及技能可学习等级来进行判断
	local heroMaxLevel = tonumber(heroInfo.max_level)
	local tmp_data = {}
	for k,v in pairs(data) do
		local skillType = 0
    	if v.type ~= nil then
    		skillType = tonumber(v.type)
    	end
    	if skillType ~= 0 and skillType ~= 2 and v.general == heroInfo.id then
	    	local obtain = 0
			if skillTable ~= nil and skillTable[k] ~= nil then
				obtain = 1
			end
			local learn_lv = math.tonumber(v.learn_lv or 0)
			if learn_lv <= heroMaxLevel then
				tmp_data[k] = {skillId = k, obtain = obtain}
			end
    	end
  	end
    
  	-- 筛选高级技能逻辑
  	for skillId, skillData in pairs(tmp_data) do
  		local tmp = data[skillId]
		  local delete_high_data = {}
  		if tmp.replace then
  			local tbl = string.split(tmp.replace, ";")
  			for i, key in pairs(tbl) do
  				if tmp_data[key] then
  					if tmp_data[key].obtain == 1 then
  						-- 如果高级技能存在，且已经学会,丢弃自己
  						tmp_data[skillId] = nil
  						break
  					else
  						-- 如果高级技能没学会，则丢弃高级技能
						delete_high_data[key] = clone(tmp_data[key])
  						tmp_data[key] = nil
  					end
  				end
  			end
  		end

		-- 传承开启且完成传承，用传承技能变成被动技能，删除主动技能
	    if CCCommonUtilsForLua:isFunOpenByKey("hero_talent_skill_inheritance") then 
	    	if tmp then 
				local newSkillId = HeroManager.getInheritSkillId(tmp.general, skillId)
				if skillId ~= newSkillId then 
					tmp_data[skillId] = nil

					-- 没有传承技能的高级技能显示一个出来
					for k_h, v_h in pairs(delete_high_data) do
						local new_high_id = HeroManager.getInheritSkillId(tmp.general, k_h)
						if new_high_id == k_h then
							tmp_data[k_h] = v_h
							break
						end
					end
				end
			end
	    end 
  	end
  		
  	-- 重新组织顺序逻辑
  	for skillId, skillData in pairs(tmp_data) do
        if skillData.obtain == 1 then
            power = power + HeroPowerController:getInstance():getHeroOneSkillPower(skillId, 1) --老的英雄技能最大等级都是1级，策划让写死1级
        end
  	end
    return power
end

--获取一条技能的战力
function HeroPowerController:getHeroOneSkillPower(skillId, skillLv)
    local power = 0
    local summary = PowerCtrl:getInstance():getSummary("Single_HeroStar")
    if skillLv > 0 then
        power = summary:summaryPower(skillId, skillLv)
    end
	return power
end

--英雄专有(官职)技能战力
function HeroPowerController:getHeroBaseSkillPower(heroId)
    local power = 0
    local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
    if HeroStarSkillTreeCtl:isOpen(heroId) then
        local id  = CCCommonUtilsForLua:call("getPropByIdGroup","general_base",heroId,"skill_show_UI")
        local xmlData = CCCommonUtilsForLua:getGroupByKey("general_base_skill_tree")
        local data = xmlData[id]
        local skillIds = string.split(data.skill_id,"|")
        for i,id in ipairs(skillIds) do
            local skillCanUnlock = HeroStarSkillTreeCtl:isSkillCanUnlock(heroId, id)
            if skillCanUnlock then --技能解锁了
                local skillLv = HeroStarSkillTreeCtl:getSkillLv(heroId, id)
                power = power + HeroPowerController:getInstance():getHeroOneSkillPower(id, skillLv)
            end
        end
    end
	return power
end

function HeroPowerController:getHeroBadgePower(heroInfo)
    local power = 0
    -- 英雄信物
    local control = require('game.hero.badge.HeroBadgeController'):getInstance()
    local configModel = control:getConfigModel()
    local isOpen = control:isOpenBadge() and heroInfo.obtain
    -- 刷新信物
    if not isOpen then
        return power
    end
    
    local uuid = heroInfo:getHeroBadge()
    if uuid ~= '0' then
        local model = HeroBadgeController:getInstance():getBadgeModel()
        local badgeObj = model:getHeroBadgeByUuid(uuid)
        if badgeObj then
            power = control:getSingleHeroBadgeAllPower(badgeObj.attUpLevel, badgeObj.baseConfig.color, badgeObj.star, badgeObj.level)
        end
    end
    return power
end

--英雄战技书战力
function HeroPowerController:getHeroTacticsBookPower(heroId)
    local bookInfo = BattleBookCtl.getInstance():getBookInfoByHeroId(heroId)
    local power = BattleBookCtl.getInstance():getBookPower(bookInfo)
    return power
end

function HeroPowerController:getHeroEquipPower(heroId)
    local power = 0
    for i=0,5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
            if equipInfo ~= nil then
                power = power + HeroPowerController:getHeroEquipmentPower(equipInfo)
            end
        end
    end
    return power
end

function HeroPowerController:getHeroAllEquipGemPower(heroId)
    local power = 0
    for i=0,5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
            if equipInfo ~= nil then
                power = power + HeroPowerController:getHeroAllGemPower(equipInfo)
            end
        end
    end
    return power
end

function HeroPowerController:getHeroAllGemPower(equipInfo)
    local power = 0
    --宝石列表
    local arrGems = {}
    local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
    if CCCommonUtilsForLua:isFunOpenByKey("gem") then
        arrGems = EquipmentGemController:getEquipGems(equipInfo:call("getGems"))
    end
    for i = 1, 3 do
        if arrGems[i] then
            power = power + HeroPowerController:getHeroGemPower(arrGems[i].type, arrGems[i].expType, arrGems[i].color, arrGems[i].level)
        end
    end
    return power
end

--装备宝石战力
function HeroPowerController:getHeroGemPower(type, subType, color, level)
    local summary = PowerCtrl:getInstance():getSummary("WithHero_Gem")
    local power = summary:summaryPower(tostring(type), tostring(subType), tostring(color), tostring(level))
	return power
end

function HeroPowerController:getHeroAllEquipSuitPower(heroId)
    local power = 0
    for i=0,5 do
        local equipUuid = EquipmentController:call("FindOnEquipBySite", tonumber(i), tostring(heroId))
        if equipUuid ~= "" then
            local equipInfo = EquipmentController:call("getMyEquipInfoByUuid", tostring(equipUuid))
            if equipInfo ~= nil then
                local suitIds ={equipInfo:call("getSuitId")}
                suitIds = equipInfo:call('getSuitIdsStr')
                suitIds = string.split(suitIds, '|')
                for i,v in ipairs(suitIds) do
                    if (v ~= nil and v ~= "0" and v ~= "" and isFunOpenByKey("suit")) then
                        power = power + HeroPowerController:getHeroSuitPower(v)
                    end
                end
            end
        end
    end
    return power
end

--英雄穿戴的装备套装战力
function HeroPowerController:getHeroSuitPower(suitId)
    local summary = PowerCtrl:getInstance():getSummary("WithHero_Suit")
    local power = summary:summaryPower(tostring(suitId))
	return power
end

function HeroPowerController:getHeroEquipmentPower(equipInfo)
    local power = 0
    local equipId = equipInfo:call('getEquipId')

    --强化等级
    local strengthLevel = 0
    local isCanStrength = equipInfo:call('getCanStrength') and isFunOpenByKey("equipment_strengthen")
    if(isCanStrength) then
        strengthLevel = equipInfo:call('getStrengthLevel') 
    end

    --额外属性列表
    local arrExtAttr = {}
    local retrofitCtr = EquipRetrofitController:getInstance()
    local open = retrofitCtr:isOpenRetrofit()
    open = open and equipInfo:call('getRetrofit')
    if open then
        local strExtAttr = equipInfo:call('getRetrofitAttrStr')
        local configModel = retrofitCtr:getConfigModel()
        local equipCfg = configModel:getEquipDataById(equipId)
        local attribute_ids = string.split(equipCfg.attribute_id, ';')
        local tblOne = string.split(strExtAttr,"|")
        if tblOne ~= nil and attribute_ids ~= nil and #tblOne == #attribute_ids then
            for i,v in ipairs(tblOne) do
                local tbl = string.split(v,";")
                table.insert(arrExtAttr, {
                    id = attribute_ids[i],
                    level = tbl[1]
                })
            end
        end
    end

    --随机属性
    local arrRandom = {}
    local showDias = equipInfo:getProperty("showDias")
    local extraPropStr = equipInfo:getProperty("extraPropStr")
    local tmpVec = string.split(extraPropStr, "|")
    for i, extCfg in pairs(tmpVec) do
        if extCfg ~= "" then
            local tbl = string.split(extCfg, ",")
            if tbl ~= nil then
                table.insert(arrRandom, tbl[1])
            end
        end
    end
    
    power = HeroPowerController:getEquipmentSumPower(equipId, strengthLevel, arrExtAttr, arrRandom)

    return power
end

function HeroPowerController:getEquipmentSumPower(equipId, strengthLevel, arrExtAttr, arrRandom)
   
   local summary_data = CCCommonUtilsForLua:call("getPropByIdGroup", "power_summary", "WithHero_Equip", "formulaIds")
    if summary_data == "" then
        return 0
    end
    local power1 = 0
    local power2 = 0
    local power3 = 0
    local summary_data_ids = string.split(summary_data, ";") 
    for index, value in ipairs(summary_data_ids) do
        if value == "WithHero_EquipBase" then
            --装备基础战力
            local key1 = string.format("%d;%d", equipId, strengthLevel)
            power1 = EquipmentController:getEquipmentBasePower(key1)
        elseif value == "WithHero_EquipAttr" then
            --装备额外属性战力
            for i = 1, #arrExtAttr do
                power2 = power2 + EquipmentController:getEquipmentAttPower(arrExtAttr[i].id, arrExtAttr[i].level)
            end
        elseif value == "WithHero_EquipRandom" then
            --装备随机属性战力
            for i = 1, #arrRandom do
                power3 = power3 + EquipmentController:getEquipmentRandomPower(arrRandom[i], equipId, strengthLevel)
            end
        end
    end
    
    local powerTotal = power1 + power2 + power3
    return powerTotal
end

return HeroPowerController
