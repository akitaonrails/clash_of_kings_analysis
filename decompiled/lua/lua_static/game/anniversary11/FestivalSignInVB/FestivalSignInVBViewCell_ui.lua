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
local FestivalSignInVBViewCell_ui = class("FestivalSignInVBViewCell_ui")

--#ui propertys


--#function
function FestivalSignInVBViewCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInVBViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalSignInVBViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalSignInVBViewCell_ui:initLang()
end

function FestivalSignInVBViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInVBViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalSignInVBViewCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView2", "game.anniversary11.FestivalSignIn.FestivalSignInRewardCell", 0, 1, "FestivalSignInRewardCell")
	TableViewSmoker:createView(self, "m_tableView1", "game.anniversary11.FestivalSignIn.FestivalSignInRewardCell", 0, 1, "FestivalSignInRewardCell")
end

function FestivalSignInVBViewCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalSignInVBViewCell_ui

