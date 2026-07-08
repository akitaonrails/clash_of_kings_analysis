----------------------------
-- Author: Elex
-- Date: 2018-04-26 Thursday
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
local AllServerRankDetailCell_ui = class("AllServerRankDetailCell_ui")

--#ui propertys


--#function
function AllServerRankDetailCell_ui:create(owner, viewType, paramTable)
	local ret = AllServerRankDetailCell_ui.new()
	CustomUtility:LoadUi("AllServerRankDetailCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllServerRankDetailCell_ui:initLang()
end

function AllServerRankDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllServerRankDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllServerRankDetailCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return AllServerRankDetailCell_ui

