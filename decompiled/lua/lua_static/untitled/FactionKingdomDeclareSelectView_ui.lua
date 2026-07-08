----------------------------
-- Author: Elex
-- Date: 2023-07-21 Friday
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
local FactionKingdomDeclareSelectView_ui = class("FactionKingdomDeclareSelectView_ui")

--#ui propertys


--#function
function FactionKingdomDeclareSelectView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomDeclareSelectView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomDeclareSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionKingdomDeclareSelectView_ui:initLang()
end

function FactionKingdomDeclareSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomDeclareSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomDeclareSelectView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function FactionKingdomDeclareSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function FactionKingdomDeclareSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "", 2, 0, "")
end

function FactionKingdomDeclareSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionKingdomDeclareSelectView_ui

