----------------------------
-- Author: Elex
-- Date: 2020-06-10 Wednesday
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
local AssociationFavoriteActListCell_ui = class("AssociationFavoriteActListCell_ui")

--#ui propertys


--#function
function AssociationFavoriteActListCell_ui:create(owner, viewType, paramTable)
	local ret = AssociationFavoriteActListCell_ui.new()
	CustomUtility:LoadUi("AssociationFavoriteActListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AssociationFavoriteActListCell_ui:initLang()
end

function AssociationFavoriteActListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AssociationFavoriteActListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AssociationFavoriteActListCell_ui:onClickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBtn", pSender, event)
end

return AssociationFavoriteActListCell_ui

