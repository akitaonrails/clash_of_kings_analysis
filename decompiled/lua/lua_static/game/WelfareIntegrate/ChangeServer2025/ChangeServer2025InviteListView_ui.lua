----------------------------
-- Author: Elex
-- Date: 2025-10-15 Wednesday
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
local ChangeServer2025InviteListView_ui = class("ChangeServer2025InviteListView_ui")

--#ui propertys


--#function
function ChangeServer2025InviteListView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025InviteListView_ui.new()
	CustomUtility:LoadUi("ChangeServer2025InviteListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025InviteListView_ui:initLang()
	LabelSmoker:setText(self.m_tipTxt, "2000446")
	LabelSmoker:setText(self.m_labelTitle, "105075")
end

function ChangeServer2025InviteListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025InviteListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025InviteListView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ChangeServer2025InviteListView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ChangeServer2025InviteListView_ui

