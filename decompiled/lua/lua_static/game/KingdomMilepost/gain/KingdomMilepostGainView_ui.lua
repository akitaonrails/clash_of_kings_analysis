----------------------------
-- Author: Elex
-- Date: 2022-07-25 Monday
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
local KingdomMilepostGainView_ui = class("KingdomMilepostGainView_ui")

--#ui propertys


--#function
function KingdomMilepostGainView_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostGainView_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostGainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostGainView_ui:initLang()
	LabelSmoker:setText(self.m_label1, "683922")
	LabelSmoker:setText(self.m_label2, "683923")
	LabelSmoker:setText(self.m_label3, "683924")
	LabelSmoker:setText(self.m_title, "683920")
	LabelSmoker:setText(self.m_stateLabel, "683925")
end

function KingdomMilepostGainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostGainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostGainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView12", "game.KingdomMilepost.gain.KingdomMilepostGainDesCell", 1, 5, "KingdomMilepostGainDesCell")
	TableViewSmoker:createView(self, "m_effectList", "game.KingdomMilepost.gain.KingdomMilepostGainItemCell", 1, 10, "KingdomMilepostGainItemCell")
end

function KingdomMilepostGainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostGainView_ui

