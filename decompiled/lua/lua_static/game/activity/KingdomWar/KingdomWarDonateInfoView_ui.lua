----------------------------
-- Author: Elex
-- Date: 2019-03-22 Friday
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
local KingdomWarDonateInfoView_ui = class("KingdomWarDonateInfoView_ui")

--#ui propertys


--#function
function KingdomWarDonateInfoView_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDonateInfoView_ui.new()
	CustomUtility:LoadUi("KingdomWarDonateInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomWarDonateInfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "190371")
end

function KingdomWarDonateInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDonateInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarDonateInfoView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function KingdomWarDonateInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.KingdomWar.KingdomWarDonateInfoCell", 1, 20, "KingdomWarDonateInfoCell")
end

function KingdomWarDonateInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomWarDonateInfoView_ui

