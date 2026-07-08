----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local TreasureFamBattleResultView_ui = class("TreasureFamBattleResultView_ui")

--#ui propertys


--#function
function TreasureFamBattleResultView_ui:create(owner, viewType)
	local ret = TreasureFamBattleResultView_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("TreasureFamBattleResultView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function TreasureFamBattleResultView_ui:initLang()
	LabelSmoker:setText(self.m_desLabel, "4512057")
	LabelSmoker:setText(self.m_winDesLabel, "4512044")
	LabelSmoker:setText(self.m_lostDesLabel1, "4512045")
	LabelSmoker:setText(self.m_lostIconLabel1, "119012")
	LabelSmoker:setText(self.m_lostIconLabel2, "175673")
	LabelSmoker:setText(self.m_lostIconLabel3, "5600002")
	LabelSmoker:setText(self.m_pLabelTTF29, "m_buyNode")
	ButtonSmoker:setText(self.m_okButton, "9400630")
end

function TreasureFamBattleResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamBattleResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamBattleResultView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function TreasureFamBattleResultView_ui:onLostButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLostButton1Click", pSender, event)
end

function TreasureFamBattleResultView_ui:onLostButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLostButton2Click", pSender, event)
end

function TreasureFamBattleResultView_ui:onLostButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLostButton3Click", pSender, event)
end

function TreasureFamBattleResultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_robTableView", "game.TreasureFam.TreasureFamBattleResultCell", 0, 5, "TreasureFamBattleResultCell")
end

function TreasureFamBattleResultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureFamBattleResultView_ui

