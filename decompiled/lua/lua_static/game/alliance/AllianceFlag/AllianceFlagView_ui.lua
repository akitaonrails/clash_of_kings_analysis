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
local AllianceFlagView_ui = class("AllianceFlagView_ui")

--#ui propertys


--#function
function AllianceFlagView_ui:create(owner, viewType, paramTable)
	local ret = AllianceFlagView_ui.new()
	CustomUtility:LoadUi("AllianceFlagNewView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceFlagView_ui:initLang()
	LabelSmoker:setText(self.m_lbText, "115801")
	ButtonSmoker:setText(self.m_btn1, "52052006")
	ButtonSmoker:setText(self.m_btn2, "52052007")
end

function AllianceFlagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceFlagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceFlagView_ui:onChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChangeClick", pSender, event)
end

function AllianceFlagView_ui:onCancleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancleClick", pSender, event)
end

function AllianceFlagView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

function AllianceFlagView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

function AllianceFlagView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.alliance.AllianceFlag.AllianceCheckViewCell", 0, 4, "AllianceCheckViewCell")
end

function AllianceFlagView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceFlagView_ui

