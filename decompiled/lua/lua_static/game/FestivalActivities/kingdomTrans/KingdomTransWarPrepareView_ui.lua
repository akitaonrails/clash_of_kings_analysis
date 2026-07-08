----------------------------
-- Author: Elex
-- Date: 2019-07-11 Thursday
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
local KingdomTransWarPrepareView_ui = class("KingdomTransWarPrepareView_ui")

--#ui propertys


--#function
function KingdomTransWarPrepareView_ui:create(owner, viewType, paramTable)
	local ret = KingdomTransWarPrepareView_ui.new()
	CustomUtility:LoadUi("KingdomTransWarPrepareView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomTransWarPrepareView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "146381")
	LabelSmoker:setText(self.m_lbStageDesc, "170201")
end

function KingdomTransWarPrepareView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomTransWarPrepareView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomTransWarPrepareView_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function KingdomTransWarPrepareView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewTask", "game.FestivalActivities.kingdomTrans.KingdomTransWarPrepareViewCell", 1, 8, "KingdomTransWarPrepareViewCell")
end

function KingdomTransWarPrepareView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomTransWarPrepareView_ui

