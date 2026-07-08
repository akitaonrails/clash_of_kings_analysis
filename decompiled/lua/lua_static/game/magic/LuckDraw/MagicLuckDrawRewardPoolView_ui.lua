----------------------------
-- Author: Elex
-- Date: 2024-07-10 Wednesday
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
local MagicLuckDrawRewardPoolView_ui = class("MagicLuckDrawRewardPoolView_ui")

--#ui propertys


--#function
function MagicLuckDrawRewardPoolView_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawRewardPoolView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicLuckDrawRewardPoolView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MagicLuckDrawRewardPoolView_ui:initLang()
end

function MagicLuckDrawRewardPoolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawRewardPoolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawRewardPoolView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function MagicLuckDrawRewardPoolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.magic.LuckDraw.MagicLuckDrawRewardPoolCell", 1, 3, "MagicLuckDrawRewardPoolCell")
end

function MagicLuckDrawRewardPoolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MagicLuckDrawRewardPoolView_ui

