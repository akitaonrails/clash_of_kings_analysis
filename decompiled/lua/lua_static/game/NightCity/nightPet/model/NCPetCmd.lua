-- @Author: yanwei
-- @Date: 2021-07-19 14:44:18
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 14:44:18
-- 消息相关
local NCPetCmd = class('NCPetCmd')

function NCPetCmd:ctor()
    self.control = NCPetController:getInstance()
end

-- local NCPetDebug = Drequire('game.NightCity.nightPet.NCPetDebug')
-- if NCPetDebug.Debug then
--     function utils.requestServer(name, params, localArg, callFunc)
--         -- Debug Test
--         Dprint('nightPet-request:', name)
--         local tab = NCPetDebug[name]
--         if tab then
--             local entry = nil
--             entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt)
--                 if entry then
--                     cc.Director:getInstance():getScheduler():unscheduleScriptEntry(entry)
--                 end
--                 Dprint('nightPet-response:')
--                 dump(tab)
--                 callFunc(tab)
--             end, 0.01, false)
--         end
--     end
-- end

function NCPetCmd:reqTest()
    utils.requestServer('nightPet.test', {{"num",CCInteger:create(1)}, {'actId', CCString:create(1)}}, nil, function ( tbl )
        local model = self.control:getPetModel()
        -- gNotifierCenter:trigger(Events.LuckyPlatinumLottery, tbl)
	end )
end
--[[
    公共消息体：
    skillObj|dictionary
    {
        uuid|string 技能唯一id
        baseId|string 技能配置Id
        level|int 等级
        cTime|int 冷却结束时间戳(没有字段表示技能可使用)
        exp|int 当前等级的经验 
    }
    petObj|dictionary
    {

        baseId|string 宠物列表配置id
        levle|int 等级
        stage|int 品阶
        train|int 1训练中 0未训练
        exp|int 当前等级的经验

        skill|array 技能
            {
                skillObj
            }
    }
]]
--[[
    宠物列表
nightPet.list
参数：无
返回
list|array
    [
        petObj
    ]
]]
function NCPetCmd:reqList()
    local params = nil
    utils.requestServer('nightPet.list', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        model:parse(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnList, tbl)
	end )
end

--[[
    宠物碎片合成
nightPet.itemMerge
参数
itemId|string 道具id
返回
petObj|petObj 合成的宠物
]]

function NCPetCmd:reqItemMerge(itemId)
    local params = {
        {"itemId",CCString:create(itemId)}
    }
    utils.requestServer('nightPet.itemMerge', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.itemId = itemId
        model:parseItemMerge(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnItemMerge, tbl)
	end )
end

--[[
    宠物升级
nightPet.upgrade
参数
baseId|   宠物列表配置id
type|int 升级的类型  1点击相应道具 2提升一级 3一键升级
itemId|string type为1时传递道具id
返回
level|int 宠物等级
exp|int  宠物经验
petObj|petObj 宠物信息
]]
function NCPetCmd:reqUpgrade(baseId, type, itemId)
    -- 宠物升级
    -- 判断经验溢出提示
    -- 52237011=经验值即将溢出，确实是否继续使用该物品?
    local function done()
        local params = {
            {"baseId",CCString:create(baseId)},
            {"type",CCInteger:create(type)}
        }
        if itemId then
            table.insert(params, {"itemId",CCString:create(itemId)})
        end
        utils.requestServer('nightPet.upgrade', params, nil, function ( tbl )
            local model = self.control:getPetModel()
            tbl.baseId = baseId
            tbl.type = type
            tbl.itemId = itemId
            model:parseUpgrade(tbl)
            self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnUpgrade, tbl)
        end )
    end
    local petModel = self.control:getPetModel()
    if petModel:checkExpOver(baseId, type, itemId) then
        YesNoDialog:show(getLang("52237011"), done)
    else
        done()
    end
end

--[[
    宠物升阶
nightPet.upStage
参数
baseId|   宠物列表配置id
返回
petObj|petObj 升级的宠物
]]
function NCPetCmd:reqUpStage(baseId)
    local params = {
        {"baseId",CCString:create(baseId)}
    }
    utils.requestServer('nightPet.upStage', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        model:parseUpStage(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnUpStage, tbl)
	end )
end

--[[
    宠物技能升级
nightPetSkill.upgrade
参数
baseId|string 宠物列表配置id
groupId|string 技能配置Id
itemId|string 消耗的道具
返回
baseId|string 宠物列表配置id
skillObj|skillObj 技能信息
]]
function NCPetCmd:reqSkillUpgrade(baseId, groupId, itemId, numItem)
    local params = {
        {"baseId",CCString:create(baseId)},
        {"groupId",CCString:create(groupId)},
        {"itemId",CCString:create(itemId)},
    }
    if numItem ~= nil then
        table.insert(params, {"numItem",CCInteger:create(numItem)})
    end
    utils.requestServer('nightPetSkill.upgrade', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        tbl.groupId = groupId
        tbl.itemId = itemId
        model:parseSkillUpgrade(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetSkillOnUpgrade, tbl)
	end )
end
--[[
    宠物技能使用
nightPetSkill.use
参数
baseId|string 宠物列表配置id
groupId|string 技能配置Id
返回
baseId|string 宠物列表配置id
skillObj|skillObj 技能信息
]]
function NCPetCmd:reqSkillUse(baseId, groupId)
    if not self.control:checkUsePetSkill(baseId, groupId) then
        return
    end
    local params = {
        {"baseId",CCString:create(baseId)},
        {"groupId",CCString:create(groupId)},
    }
    utils.requestServer('nightPetSkill.use', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        tbl.groupId = groupId
        model:parseSkillUse(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetSkillOnUse, tbl)
	end )
end

--[[
宠物军团技能激活
nightPetArmySkill.active
参数
baseId|string 宠物列表配置id
groupId|string 技能配置Id
返回
baseId|string 宠物列表配置id
armySkill|armySkillObj 技能信息
]]
function NCPetCmd:reqArmySkillActive(baseId, groupId)
    -- 军团技能激活
    local params = {
        {"baseId",CCString:create(baseId)},
        {"groupId",CCString:create(groupId)}
    }
    utils.requestServer('nightPetArmySkill.active', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        model:parseArmySkillActive(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetArmySkillOnActive, tbl)
    end )
end

--[[
宠物军团技能升级
nightPetArmySkill.upgrade
参数
baseId|string 宠物列表配置id
groupId|string 技能配置Id
返回
baseId|string 宠物列表配置id
armySkill|armySkillObj 技能信息
]]
function NCPetCmd:reqArmySkillUpgrade(baseId, groupId)
    -- 军团技能升级
    local params = {
        {"baseId",CCString:create(baseId)},
        {"groupId",CCString:create(groupId)}
    }
    utils.requestServer('nightPetArmySkill.upgrade', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        model:parseArmySkillUpgrade(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetArmySkillOnUpgrade, tbl)
    end )
end

--[[
宠物军团技能进阶
nightPetArmySkill.upstage
参数
baseId|string 宠物列表配置id
groupId|string 技能配置Id
返回
baseId|string 宠物列表配置id
armySkill|armySkillObj 技能信息
]]
function NCPetCmd:reqArmySkillUpstage(baseId, groupId)
    -- 军团技能进阶
    local params = {
        {"baseId",CCString:create(baseId)},
        {"groupId",CCString:create(groupId)}
    }
    utils.requestServer('nightPetArmySkill.upstage', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        model:parseArmySkillUpstage(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetArmySkillOnUpstage, tbl)
    end )
end

--[[
    英雄与宠物绑定
nightPetArmySkill.bind
heroId|int 英雄id
baseId|string 宠物列表配置id
返回
无
]]
function NCPetCmd:reqPetHeroBind(heroId, baseId)
    if not self.control:canOperateHero(heroId) then
        return
    end
    heroId = tonumber(heroId)
    local params = {
        {"baseId",CCString:create(baseId)},
        {"heroId",CCInteger:create(heroId)}
    }
    utils.requestServer('nightPetArmySkill.bind', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        tbl.heroId = heroId
        model:parseBindHero(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnBindHero, tbl)
    end )
end

--[[
    英雄与宠物解除绑定
nightPetArmySkill.unbind
heroId|int 英雄id
baseId|string 宠物列表配置id
返回
无
]]
function NCPetCmd:reqPetHeroUnbind(heroId, baseId)
    if not self.control:canOperateHero(heroId) then
        return
    end
    heroId = tonumber(heroId)
    local params = {
        {"baseId",CCString:create(baseId)},
        {"heroId",CCInteger:create(heroId)}
    }
    utils.requestServer('nightPetArmySkill.unbind', params, nil, function ( tbl )
        local model = self.control:getPetModel()
        tbl.baseId = baseId
        tbl.heroId = heroId
        model:parseUnbindHero(tbl)
        self.control:getNoticeCenter():trigger(NightCityEvents.NightPetOnUnbindHero, tbl)
    end )
end

return NCPetCmd