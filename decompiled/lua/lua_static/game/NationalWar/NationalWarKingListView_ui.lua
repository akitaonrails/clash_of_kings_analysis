----------------------------
-- Author: Elex
-- Date: 2019-07-29 Monday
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
local NationalWarKingListView_ui = class("NationalWarKingListView_ui")

--#ui propertys


--#function
function NationalWarKingListView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarKingListView_ui.new()
	CustomUtility:LoadUi("NationalWarKingListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarKingListView_ui:initLang()
end

function NationalWarKingListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarKingListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarKingListView_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function NationalWarKingListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return NationalWarKingListView_ui

