-- @Author: yanwei
-- @Date: 2021-08-17 15:53:16
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-17 15:53:16
-- 宠物属性debug
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetProsDebug = class('NCPetProsDebug', PopupBaseView)

local NCPetProsDebugCell = class('NCPetProsDebugCell', CCTableViewCell)

function NCPetProsDebug:create()
    local view = NCPetProsDebug.new()
    CCBLoadFile('NCPetProsDebug', view)
    if view:initView() then
        return view
    end
end

function NCPetProsDebug:initView()
    if self:init(true, 0) then
        self.control = NCPetController:getInstance()
        self.petModel = self.control:getPetModel()
        self.configModel = self.control:getConfigModel()
        self.m_dataList = {}
        self.m_tableView = Utils.createTableView({parent = self.m_nodeList, owner = self})
        return true
    end
end

function NCPetProsDebug:parseSkill(petObj, petSkill, effects)
    -- 解析作用号数组
    local now = getTimeStamp()
    local skill_base = self.configModel:getNightPetSkillBaseByGroupLv(petSkill.groupId, petSkill.level)
    local function parseBuff(buffs, groupId)
        if table.isNilOrEmpty(buffs) then
            return
        end
        for i,v in ipairs(buffs) do
            local beginTime = tonumber(v.beginTime)/1000
            local endTime = tonumber(v.endTime)/1000
            if now>=beginTime and now<=endTime then
                local data = {effect = v, baseId = petObj.baseId, groupId = groupId, skill_baseId = skill_base.id}
                table.insert(effects, data)
            end
        end
    end
    parseBuff(petSkill.buff, petSkill.groupId)
	parseBuff(petSkill.buffUsable, petSkill.groupId)
end

function NCPetProsDebug:parsePet(petObj, effects)
    local skills = petObj.skill
    for i, v in ipairs(skills) do
        self:parseSkill(petObj, v, effects)
    end
end

function NCPetProsDebug:showPetSkillPros(petObj, skillObj)
    -- 单个技能的
    if not petObj or not skillObj then
        return
    end
    local effects = {}
    self:parseSkill(petObj, skillObj, effects)
    table.sort(effects, function (a, b)
        return a.effect.effectId<b.effect.effectId
    end)
    self.m_dataList = effects
    Utils.reloadData(self.m_tableView)
end

function NCPetProsDebug:showPetPros(petObj)
    -- 单个宠物的属性
    if not petObj then
        return
    end
    local effects = {}
    self:parsePet(petObj, effects)
    table.sort(effects, function (a, b)
        return a.effect.effectId<b.effect.effectId
    end)
    self.m_dataList = effects
    Utils.reloadData(self.m_tableView)
end

function NCPetProsDebug:cellSizeForTable(tab, idx)
    return 600, 60
end

function NCPetProsDebug:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = NCPetProsDebugCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCPetProsDebug:numberOfCellsInTableView()
    return #self.m_dataList
end

function NCPetProsDebug:onClickBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

----------------cell---------------

function NCPetProsDebugCell:create()
    local cell = NCPetProsDebugCell.new()
    cell:initCell()
    return cell
end

function NCPetProsDebugCell:initCell()
    local lbl = cc.Label:create()
    lbl:setSystemFontSize(20)
    self:addChild(lbl)
    lbl:setPosition(cc.p(300, 30))
    lbl:setDimensions(600,0)
    self.m_des = lbl
end

function NCPetProsDebugCell:refreshCell(info, idx)
    -- body
    local content = {'baseId:', info.baseId, ', groupId:', info.groupId, ', skill_baseId:', info.skill_baseId, ', effectId:', info.effect.effectId, ', effectValue:', info.effect.effectValue}
    self.m_des:setString(table.concat(content, ''))
end

return NCPetProsDebug