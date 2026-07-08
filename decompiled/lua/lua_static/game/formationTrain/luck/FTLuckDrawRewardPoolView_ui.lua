----------------------------
-- Author: Elex
-- Date: 2020-08-05 Wednesday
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
local FTLuckDrawRewardPoolView_ui = class("FTLuckDrawRewardPoolView_ui")

--#ui propertys


--#function
function FTLuckDrawRewardPoolView_ui:create(owner, viewType, paramTable)
	local ret = FTLuckDrawRewardPoolView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTLuckDrawRewardPoolView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FTLuckDrawRewardPoolView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "169941")
end

function FTLuckDrawRewardPoolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTLuckDrawRewardPoolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTLuckDrawRewardPoolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView", "game.formationTrain.luck.FTLuckDrawRewardPoolCell", 1, 5, "FTLuckDrawRewardPoolCell")
end

function FTLuckDrawRewardPoolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FTLuckDrawRewardPoolView_ui

