-- @Author: yanwei
-- @Date: 2021-09-23 17:57:58
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-09-23 17:57:58
-- 激活属性展示
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetAttribute = class('NCPetAttribute', PopupBaseView)

local NCPetAttributeCell = class('NCPetAttributeCell', cc.TableViewCell)

function NCPetAttribute:create()
    local view = NCPetAttribute.new()
	Drequire("game.NightCity.nightPet.view.NCPetAttribute_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function NCPetAttribute:initView()
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_dataList = self.petModel:getPetSkillPros()
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    Utils.reloadData(self.m_tableView)

    self.ui.m_titleLabel:setString(getLang('52237409'))-- 52237409=激活属性总览
    return true
end

function NCPetAttribute:cellSizeForTable(tab, idx)
    return 500, 50
end

function NCPetAttribute:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = NCPetAttributeCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCPetAttribute:numberOfCellsInTableView()
    return #self.m_dataList
end

function NCPetAttribute:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end


--------------NCPetAttributeCell---------------------

function NCPetAttributeCell:create()
    local cell = NCPetAttributeCell.new()
    CCBLoadFile('NCPetAttributeCell', cell)
    cell:initCell()
    return cell
end

function NCPetAttributeCell:initCell()
    
end

function NCPetAttributeCell:refreshCell(info, idx)
    -- refresh
    self.m_info = info
    local isTitle = info.title
    self.m_nodeContent:setVisible(not isTitle)
    self.m_nodeTitle:setVisible(isTitle)
    if isTitle then
        self.m_lblTitle:setString(getLang(info.config.name))
    else
        self.m_lblName:setString(getLang(info.config.name))
        self.m_lblValue:setString(DataController.LuaEffectController:getEffectFormatStr(info.effects[1], info.value))
    end
end

function NCPetAttributeCell:formatEffect(_effect, _value, _format)
    _effect = _effect or ''
    _format = _format or '%.2f'
    if not string.isNilOrEmpty(_effect) then
        _effect = string.split(_effect, ';')[1]
    end
    local format1 = CCCommonUtilsForLua:call("getEffPM", _effect)
    local format2 = CCCommonUtilsForLua:call("getEffFormat", _effect)
    return string.format("%s".._format.."%s", format1, _value, format2)
end

return NCPetAttribute