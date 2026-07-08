function getHeroEffectValue(effectId, buildUuid)
    local HeroManager = require("game.hero.HeroManager")
    local ret = 0
    -- 得到官职buff
    ret = HeroManager:getHeroOfficeBuff(effectId)
    return ret
end

function getHeroIdByBuildingKey(buildUuid)
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = ""
    if heroTable == nil then
        return ret
    end

    if buildUuid == "" then
        return ret
    end
    
    local heroOfficeTbl = HeroManager:getHeroOfficeInfo()
    if heroOfficeTbl then
        for k,v in pairs(heroOfficeTbl) do
            if v.id and tonumber(v.id) == 53830 and tonumber(string.sub(buildUuid, 1, 6)) == 400000 and v.master and v.master ~= "" then -- 总督 主城显示
                ret = v.master
                break
            end
            if v.id and tonumber(v.id) == 53833 and tonumber(string.sub(buildUuid, 1, 6)) == 419000 and v.master and v.master ~= "" then -- 护卫骑士 城门显示 
                ret = v.master
                break
            end
        end
    end 
    return ret
end

function getHeroHeadPic(heroId, skinId, isUseClassicPic)
    local HeroManager = require("game.hero.HeroManager")
    local ret = HeroManager.getHeroHeadPicName(heroId, skinId, isUseClassicPic)
    return ret
end

function getHeroXlRefineData(  )
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end
    
    ret.generalRefineCanUse = HeroManager.generalRefineCanUse
    ret.refineCountTime = HeroManager.refineCountTime
    local dict = luaToDict(ret)
    return dict
end

function getCanMarchHeroId(isDeadMarch)
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end
    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil then
            if v.obtain and (v.state == HeroState.Free or (isDeadMarch and v.state == HeroState.March and v.deadMarch)) then
                ret[i] = k
                i = i + 1
            end
        end
    end

    local arr = luaTableToArray(ret)
    return arr
end
function getCanMarchHeroIdInPve( ... )
    local PveDataController = require("game.Training.PveDataController")
    local ret = PveDataController:getInstance():getPveMarchHeroIds()
    dump(ret,"getCanMarchHeroIdInPve")
    local value = luaTableToArray(ret)
    return value
end
function getHeroInfoById(heroId)
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end
    
    local heroInfo = heroTable[heroId]
    -- dump(heroInfo, "getHeroInfoById heroInfo["..tostring(heroId).."] is: ")
    if heroInfo == nil then
        return nil
    end

    ret.type = heroInfo.type
    ret.level = heroInfo.level
    ret.subtype = heroInfo.subtype
    ret.battle = heroInfo.battle
    ret.pic = heroInfo.pic
    ret.state = heroInfo.state
    ret.obtain = tostring(heroInfo.obtain)
    
    local dict = luaToDict(ret)
    return dict
end
function getHeroInfoInPveById(heroId)
    local PveDataController = require("game.Training.PveDataController")
    local ret = PveDataController:getInstance():getPveMarchHeroInfoById(heroId)
    local dict = luaToDict(ret)
    return dict
end

function getHeroInsultAnimation(type)
    local HeroManager = require("game.hero.HeroManager")

    if type == HeroInsultType.Lash then
        package.loaded["game.hero.HeroLashAni"] = nil
        local HeroLashAni = require("game.hero.HeroLashAni")
        return HeroLashAni:create()
    elseif type == HeroInsultType.ForcedConfession then
        package.loaded["game.hero.HeroForcedConfessionAni"] = nil
        local HeroForcedConfessionAni = require("game.hero.HeroForcedConfessionAni")
        return HeroForcedConfessionAni:create()
    end

    return nil
end

function getAllHeroId()
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end
    
    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil then
            if v.obtain then
                ret[i] = k
                i = i + 1
            end
        end
    end

    local arr = luaTableToArray(ret)
    return arr
end

function getAllSortedAndObtainedHeroId()
    local HeroManager = require("game.hero.HeroManager")
    local heroList = HeroManager:getHeroInfo()
    local ret = {}
    local obtainedHeroList = {}
    if heroList == nil then
        return nil
    end

    for k,v in pairs(heroList) do
        if v ~= nil then
            if v.obtain then
                table.insert(obtainedHeroList, {
					id = k,
					obtain = v.obtain,
                    type = tonumber(v.type) or 0,
                    star = v.star
				})
            end
        end
    end

    -- 拥有的英雄的排序优化：
    -- 排序规则，优先按等级降序排列，
	-- 等级相同时，按品质降序排列（5金色、1橙色、4紫色、3蓝色、2绿色、0白色）
	-- 品质相同时按星级降序排列
	-- 星级相同按heroId排序
	local QualityMap = {
		["5"] = 1,
		["1"] = 2,
		["4"] = 3,
		["3"] = 4,
		["2"] = 5,
		["0"] = 6,
	}

	local function sortHeroLevelQualityStar(ahero, bhero)
		if ahero.level == bhero.level then
			if ahero.type == bhero.type then
				if ahero.star == bhero.star then
					return ahero.id < bhero.id
				else
					return bhero.star < ahero.star
				end
			else
				return QualityMap[tostring(ahero.type)] < QualityMap[tostring(bhero.type)]
			end
		else
			return bhero.level < ahero.level
		end
	end

    table.sort(obtainedHeroList, function (a, b)
        return sortHeroLevelQualityStar(a, b)
    end)

    for index, value in ipairs(obtainedHeroList) do
        ret[index] = value.id
    end

    local arr = luaTableToArray(ret)
    return arr
end


function addHeroExperience(heroId, goodUuid, num)
    local HeroManager = require("game.hero.HeroManager")
    HeroManager.addHeroExp(tonumber(heroId), tostring(goodUuid), tonumber(num))
end

-- 判断英雄是否有可用的技能
function isHeroHasFreeSkill(heroId)
    local hasFree = false
    local heroInfo = HeroManager.getHeroInfoById(heroId)
    if heroInfo then
        local baseData = heroInfo:getAllBaseSkillInfo()
        for _, skill in ipairs(baseData) do
            if skill:isObtain() then
                local activeSkill = HeroManager.getActiveSkillInfoById(skill.id)
                if activeSkill and activeSkill:isInCD() == false then
                    hasFree = true
                    break
                end
            end
        end
    end

    return hasFree
end