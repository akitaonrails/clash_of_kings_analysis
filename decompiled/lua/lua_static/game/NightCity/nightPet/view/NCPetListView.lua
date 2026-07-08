-- @Author: yanwei
-- @Date: 2021-07-19 15:00:55
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-07-19 15:00:55
-- 宠物列表
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetListView = class('NCPetListView', PopupBaseView)

function NCPetListView:create()
    NCPetController:getInstance():loadRes()
	local view = NCPetListView.new()
	Drequire("game.NightCity.nightPet.view.NCPetListView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function NCPetListView:initView()
    self.control = NCPetController:getInstance()
    self.noticeCenter = self.control:getNoticeCenter()
    self.petModel = self.control:getPetModel()
    -- adapt
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeList:getContentSize()
		self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
    if self.control:isOpenNCPower() then
        local cSize = self.ui.m_nodeList:getContentSize()
        local powerHeight = 120
        self.ui.m_nodeList:setContentSize(cc.size(cSize.width, cSize.height-powerHeight))
        self.ui.m_nodeList:setPositionY(self.ui.m_nodeList:getPositionY()-powerHeight)
    end

    self.m_tabIdx = 0 -- 默认选中的tab
    -- tabIdx与pet_type的映射
    self.m_pet_types = {
        [0] = 0,
        [1] = 1,
        [2] = 2,
        [3] = 3,
    }
    for i = 0, 3 do
        local tpe = self.m_pet_types[i]
        self.ui['m_tabLabel'..i]:setString(NCPetBaseInfo:getPetTypeName(tpe))
        NCPetBaseInfo:setPetTypeIcon(self.ui['m_tabIcon'..i], tpe)
    end
    self.m_tableView = Utils.createTableView({parent = self.ui.m_nodeList, owner = self})

    -- 激活属性
    self.ui.m_btnAttribute:setVisible(true) -- self.control:isDebug()
    -- power
    if self.control:isOpenNCPower() then
        -- powerNode
        self.m_powerNode = Drequire('game.NightCity.nightPet.view.NCPetPowerNode'):create()
        self.ui.m_nodePower:addChild(self.m_powerNode)
    end

    return true
end

function NCPetListView:refreshView()
    self:refreshTab()

    local pet_type = self.m_pet_types[self.m_tabIdx]
    self.m_dataList, self.m_dataAll = self.petModel:getPetList(pet_type)
    Utils.reloadData(self.m_tableView)
    if self.m_powerNode then
        self.m_powerNode:updateView()
    end
end

function NCPetListView:refreshTab()
    -- 刷新标签
    for i = 0, 3 do
        self.ui['m_tab'..i]:setEnabled(self.m_tabIdx~=i)
    end
end

function NCPetListView:cellSizeForTable(tab, idx)
    local info = self.m_dataList[idx+1]
    if info.tpe == 1 then
        return 640, 114
    elseif info.tpe == 2 then
        return 640, 184
    elseif info.tpe == 3 then
        return 640, 114
    end
end

function NCPetListView:tableCellAtIndex(tab, idx)
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire('game.NightCity.nightPet.view.NCPetListCell'):create()
    end
    cell:refreshCell(self.m_dataList[idx+1], idx)
    return cell
end

function NCPetListView:numberOfCellsInTableView()
    return #self.m_dataList
end

function NCPetListView:onClickBtnTab(pSender)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 点击tab
    local tag = pSender:getTag()
    self.m_tabIdx = tag
    self:refreshView()
end

function NCPetListView:onClickAttribute()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 宠物属性
    local view = Drequire('game.NightCity.nightPet.view.NCPetAttribute'):create()
    PopupViewController:addPopupView(view)
end

function NCPetListView:onItemMerge()
    -- 宠物合成
    self:refreshView()
end

function NCPetListView:onShowDetail(info)
    -- 宠物详情
    local view = Drequire('game.NightCity.nightPet.view.NCPetDetailView'):create(info)
    PopupViewController:addPopupView(view)
    view:showArrow(self.m_dataAll)
end

function NCPetListView:onPetPower(tbl)
    -- 宠物之力
    if self.m_powerNode then
        self.m_powerNode:updateView()
    end
end

function NCPetListView:onEnter()
    -- body
    self.noticeCenter:listen(NightCityEvents.NightPetOnItemMerge, self.onItemMerge, self)
    self.noticeCenter:listen(NightCityEvents.NightPetShowDetail, self.onShowDetail, self)
    self.noticeCenter:listen(NightCityEvents.NightPetUpdateList, self.refreshView, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetOnPower, self.onPetPower, self)

    self:refreshView()
    self.control:checkFirstPowerUp()
end

function NCPetListView:onExit()
    -- body
    self.noticeCenter:ignoreScope(self)
end
function NCPetListView:getGuideNode(key)
    local petData =  self.petModel:getPetData() 
    if table.isNilOrEmpty(petData) then
        return
    end
    if key == "LUA_btn_NightPet1" then
        local cell = self.m_tableView:cellAtIndex(1)
        if cell then
            return cell.m_itemList[1]
        end
    end
end
return NCPetListView