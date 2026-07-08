-- @Author: yanwei
-- @Date: 2021-10-11 16:16:02
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-10-11 16:16:02
-- 宠物之力界面
local NCPetPowerView = class('NCPetPowerView', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function NCPetPowerView:create()
    -- body
    local view = NCPetPowerView.new()
	Drequire("game.NightCity.nightPet.view.NCPetPowerView_ui"):create(view, 0)
	if view:initView(view) then
		return view
	end
end

function NCPetPowerView:initView()
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_power = self.petModel:getPetPower()
    self.m_dataList = self.petModel:getPetPowerList()
    self.m_curIdx = 1 -- 当前下标
    local level = tonumber(self.m_power.level)
    for i,v in ipairs(self.m_dataList) do
        if level == tonumber(v.level) then
            self.m_curIdx = i
            break
        end
    end
    self.m_curData = {}
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})

    self:updateView()
    -- 52237413=魔宠之力经验等于所有魔物等级之和，魔物之力升级即可获得属性。
    self.ui.m_lblDesc:setString(getLang('52237413'))
    return true
end

function NCPetPowerView:updateView()
    -- update
    self:updateArrow()
    -- 52237410=魔物之力
    -- 52237411=等级:{0}
    -- 52237412=当前
    local nowLevel = self.m_power.level
    local showLevel = self.m_curData.level
    local title = {getLang('52237410'), ' '}
    if tonumber(nowLevel) == tonumber(showLevel) then
        table.insert(title, '(')
        table.insert(title, getLang('52237412'))
        table.insert(title, ')')
    end
    self.ui.m_titleLabel:setString(table.concat(title))
    self.ui.m_lblLevel:setString(getLang('52237411', showLevel))
    self.m_tableView:reloadData()
    self.ui.m_lblEmpty:setVisible(#self.m_curData.data<=0)
end

function NCPetPowerView:updateArrow()
    -- 刷新箭头
    self.m_curIdx = math.min(self.m_curIdx, #self.m_dataList)
    self.m_curIdx = math.max(self.m_curIdx, 1)
    self.ui.m_btnLeft:setVisible(self.m_curIdx~=1)
    self.ui.m_btnRight:setVisible(self.m_curIdx~=#self.m_dataList)
    self.m_curData = self.m_dataList[self.m_curIdx]
end

function NCPetPowerView:cellSizeForTable(tab, idx)
    return 400, 50
end

function NCPetPowerView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        local NCPetPowerCell = Drequire('game.NightCity.nightPet.view.NCPetPowerCell')
        cell = NCPetPowerCell:create()
    end
    cell:refreshCell(self.m_curData.data[idx+1], idx)
    return cell
end

function NCPetPowerView:numberOfCellsInTableView()
    return #self.m_curData.data
end

function NCPetPowerView:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetPowerView:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetPowerView:onClickRight()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- right btn
    self.m_curIdx  = self.m_curIdx+1
    self:updateView()
end

function NCPetPowerView:onClickLeft()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- left btn
    self.m_curIdx  = self.m_curIdx-1
    self:updateView()
end

return NCPetPowerView