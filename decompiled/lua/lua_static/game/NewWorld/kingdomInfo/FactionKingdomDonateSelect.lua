local FactionKingdomDonateSelect = class("FactionKingdomDonateSelect", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function FactionKingdomDonateSelect:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"FactionKingdomDonateSelect.ccbi",0,nil,true,{
        "onClickBtnFaq","onClickConfirm"
    })
	self:initView()
end

function FactionKingdomDonateSelect:initView()
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.m_angelArmyController = require("game.army.angel.AngelArmyController").getInstance()
    self:initStaticTxt()
    self:initTableView()
    self:refreshView()
end

function FactionKingdomDonateSelect:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_titleTxt, getLang('115801')},
        {self.ui.m_totalTxt, getLang('682238', 0)},
        {self.ui.m_donateDes, getLang('52248250')},
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    local buttonTextArr = {
        {self.ui.m_btnConfirm, getLang('115801')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function FactionKingdomDonateSelect:refreshView()
    self:generateData()
    self:refreshDonateNum()
    local cellData = {}
    for _,soldierId in pairs(self.m_tmpArray) do
        TroopsController:call("getInstance"):call("updateTmpBattleData", soldierId, 0, soldierId, false)
        table.insert(cellData, {
            soldierId = soldierId,
            parentView = self, 
        })
    end
    self:setTableViewDataSource("m_contentTable", cellData)
end

function FactionKingdomDonateSelect:onCleanup()
end

function FactionKingdomDonateSelect:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.refreshView, ARMY_NUM_CHANGE)
end

function FactionKingdomDonateSelect:onExit()
    unregisterScriptObserver(self, ARMY_NUM_CHANGE)
end

function FactionKingdomDonateSelect:onClickBtnFaq()
	local params = {}
    params.title = getLang("138056")
    params.info = getLang("52248239",self.m_ctrl:getDonateArmyLimitLv())
    local view = Drequire("game.NewWorld.kingdomInfo.FactionKingdomTipView"):create(params)
    PopupViewController:addPopupView(view)
end

function FactionKingdomDonateSelect:initTableView()
	TableViewSmoker:createView(self.ui, 
    "m_contentTable", 
    "game.NewWorld.kingdomInfo.FactionKingdomDonateSelectCell", 
    cc.SCROLLVIEW_DIRECTION_VERTICAL, 
    5, "FactionKingdomDonateSelectCell")
end

function FactionKingdomDonateSelect:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function FactionKingdomDonateSelect:generateData()
    TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", {})
    TroopsController:call("getInstance"):setProperty("m_tmpBattleInfos", {})
    TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", {})
    self.m_tmpArray = {}
    local b_14_anyway = isFunOpenByKey("14army_attack_anyway")
    local b_angel_army = b_14_anyway == false and isFunOpenByKey("angel_army")
    local armyId_14 = {}
    if b_angel_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmy(1)
        if not string.isNilOrEmpty(self.angelArmyId_format) then
            armyId_14[self.angelArmyId_format] = true
            if self.angelArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.angelArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end

    local b_night_army = b_14_anyway == false and isFunOpenByKey("night_army")
    if b_night_army then
        local tempArmyId = self.m_angelArmyController:getSettingArmyByGroup(1, SpecialArmyGroup.NIGHT_ARMY)
        if not string.isNilOrEmpty(self.nightArmyId_format) then
            armyId_14[self.nightArmyId_format] = true
            if self.nightArmyId_format ~= tempArmyId then
                self.m_angelArmyController:setSettingArmy(1, self.nightArmyId_format)
            end
        else
            if not string.isNilOrEmpty(tempArmyId) then
                armyId_14[tempArmyId] = true
            end
        end
    end

    local minLv = self.m_ctrl:getDonateArmyLimitLv()
    local armyList = GlobalData:call("shared"):getProperty("armyList") 
    for key, value in pairs(armyList) do
        local armyLevel = value:getProperty("armyLevel")
        if value:getProperty("free") > 0 and value:getProperty("isArmy") and armyLevel + 1 >= minLv then
            local isAdd14Army = true
            if b_angel_army or b_night_army then
                if armyLevel == 13 then
                    if not armyId_14[key] then
                        isAdd14Army = false
                    end
                end
            end
            
            if isAdd14Army then
                local tmpFreeSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpFreeSoldiers")
                local tmpConfSoldiers = TroopsController:call("getInstance"):getProperty("m_tmpConfSoldiers")

                tmpFreeSoldiers[key] = value:getProperty("free")
                tmpConfSoldiers[key] = value:getProperty("free")

                TroopsController:call("getInstance"):setProperty("m_tmpFreeSoldiers", tmpFreeSoldiers)
                TroopsController:call("getInstance"):setProperty("m_tmpConfSoldiers", tmpConfSoldiers)

                local addFlag = false
                for tmp_index, tmp_value in ipairs(self.m_tmpArray) do
                    local armyId = tmp_value
                    local armyLevel = atoi(CCCommonUtilsForLua:getPropByIdGroup("arms", armyId, "level"))
                    if armyLevel - 1 < value:getProperty("armyLevel") then
                        table.insert(self.m_tmpArray, tmp_index, key)
                        addFlag = true
                        break
                    end
                end

                if not addFlag then
                    table.insert(self.m_tmpArray, key)
                end
            end
        end
    end
end


function FactionKingdomDonateSelect:refreshDonateNum()
    local count = 0
    for _,soldierId in pairs(self.m_tmpArray) do
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        if battleInfos[soldierId] ~= nil then
            count = count + battleInfos[soldierId]
        end
    end
    self.ui.m_totalTxt:setString(getLang('682238', count))
    self.ui.m_btnConfirm:setEnabled(count ~= 0)
end

function FactionKingdomDonateSelect:onClickConfirm()
    self.ui.m_btnConfirm:setEnabled(false)
    local donateArmy = ''
    for _,soldierId in pairs(self.m_tmpArray) do
        local battleInfos = TroopsController:call("getInstance"):getProperty("m_tmpBattleInfos")
        local num = battleInfos[soldierId]
        if num ~= nil and num > 0 then
            if string.isNilOrEmpty(donateArmy) then
                donateArmy = table.concat({soldierId,';',num})
            else
                donateArmy = table.concat({donateArmy,'|',soldierId,';',num})
            end
        end
    end

    self.m_ctrl:reqDonateArmy(donateArmy)
end

return FactionKingdomDonateSelect
