----------------------------
-- Author: Elex
-- Date: 2026-01-13 Tuesday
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
local FestivalSignInVBView_ui = class("FestivalSignInVBView_ui")

--#ui propertys


--#function
function FestivalSignInVBView_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInVBView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("FestivalSignInVBView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalSignInVBView_ui:initLang()
end

function FestivalSignInVBView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInVBView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalSignInVBView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FestivalSignInVBView_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

function FestivalSignInVBView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.FestivalSignInVB.FestivalSignInVBViewCell", 1, 10, "FestivalSignInVBViewCell")
end

function FestivalSignInVBView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalSignInVBView_ui

