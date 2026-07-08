----------------------------
-- Author: Elex
-- Date: 2021-01-07 Thursday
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
local AllianceFlagDonateView_ui = class("AllianceFlagDonateView_ui")

--#ui propertys


--#function
function AllianceFlagDonateView_ui:create(owner, viewType, paramTable)
	local ret = AllianceFlagDonateView_ui.new()
	CustomUtility:LoadUi("AllianceFlagDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceFlagDonateView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52052012")
	ButtonSmoker:setText(self.m_btnChange, "115801")
	ButtonSmoker:setText(self.m_btnCancle, "140050")
end

function AllianceFlagDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceFlagDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceFlagDonateView_ui:onDonateClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateClick", pSender, event)
end

function AllianceFlagDonateView_ui:onCancleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancleClick", pSender, event)
end

function AllianceFlagDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbView", "game.alliance.AllianceFlag.AllianceFlagDonateCell", 1, 10, "AllianceFlagDonateCell")
end

function AllianceFlagDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceFlagDonateView_ui

