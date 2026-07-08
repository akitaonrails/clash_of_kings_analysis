----------------------------
-- Author: Elex
-- Date: 2025-07-14 Monday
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
local FestivalSignInViewCell_ui = class("FestivalSignInViewCell_ui")

--#ui propertys


--#function
function FestivalSignInViewCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalSignInViewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalSignInViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalSignInViewCell_ui:initLang()
end

function FestivalSignInViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalSignInViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalSignInViewCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView2", "game.anniversary11.FestivalSignIn.FestivalSignInRewardCell", 0, 1, "FestivalSignInRewardCell")
	TableViewSmoker:createView(self, "m_tableView1", "game.anniversary11.FestivalSignIn.FestivalSignInRewardCell", 0, 1, "FestivalSignInRewardCell")
end

function FestivalSignInViewCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalSignInViewCell_ui

