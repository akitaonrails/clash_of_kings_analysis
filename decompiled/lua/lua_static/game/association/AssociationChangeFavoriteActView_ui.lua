----------------------------
-- Author: Elex
-- Date: 2020-06-09 Tuesday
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
local AssociationChangeFavoriteActView_ui = class("AssociationChangeFavoriteActView_ui")

--#ui propertys


--#function
function AssociationChangeFavoriteActView_ui:create(owner, viewType, paramTable)
	local ret = AssociationChangeFavoriteActView_ui.new()
	CustomUtility:LoadUi("AssociationChangeFavoriteActView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AssociationChangeFavoriteActView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel1, "9201282")
	LabelSmoker:setText(self.m_titleLabel2, "9201341")
	ButtonSmoker:setText(self.m_btnConfirm, "101274")
end

function AssociationChangeFavoriteActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AssociationChangeFavoriteActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AssociationChangeFavoriteActView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AssociationChangeFavoriteActView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function AssociationChangeFavoriteActView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.association.AssociationFavoriteActListCell", 1, 5, "AssociationFavoriteActListCell")
end

function AssociationChangeFavoriteActView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AssociationChangeFavoriteActView_ui

