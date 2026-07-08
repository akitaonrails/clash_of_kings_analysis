-- @Author: yanwei
-- @Date: 2021-10-11 17:39:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-10-11 17:39:35
-- 宠物之力提升一级的弹框
local NCPetPowerUp = class('NCPetPowerUp', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function NCPetPowerUp:create(lastLevel)
    -- body
    local view = NCPetPowerUp.new()
	Drequire("game.NightCity.nightPet.view.NCPetPowerUp_ui"):create(view, 0)
	if view:initView(lastLevel) then
		return view
	end
end

function NCPetPowerUp:initView(lastLevel)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    self.m_power = self.petModel:getPetPower()
    lastLevel = lastLevel or self.m_power.lastLevel
    self.m_curData = self.petModel:getPetPowerUpData(lastLevel, self.m_power.level)
    self.m_dataList = self.m_curData.data
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_tableView:reloadData()

    self.ui.m_lblLv1:setString(lastLevel)
    self.ui.m_lblLv2:setString(self.m_power.level)
    --52237410=魔物之力
    self.ui.m_titleLabel:setString(getLang('52237410'))
    return true
end

function NCPetPowerUp:cellSizeForTable(tab, idx)
    return 400, 50
end

function NCPetPowerUp:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        local NCPetPowerCell = Drequire('game.NightCity.nightPet.view.NCPetPowerCell')
        cell = NCPetPowerCell:create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCPetPowerUp:numberOfCellsInTableView()
    return #self.m_dataList
end

function NCPetPowerUp:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetPowerUp:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

return NCPetPowerUp