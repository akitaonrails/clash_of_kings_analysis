----------------------------
-- Author: Elex
-- Date: 2021-07-15 Thursday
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
local AmazonAdView_ui = class("AmazonAdView_ui")

--#ui propertys


--#function
function AmazonAdView_ui:create(owner, viewType, paramTable)
	local ret = AmazonAdView_ui.new()
	CustomUtility:LoadUi("AmazonAdView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AmazonAdView_ui:initLang()
	LabelSmoker:setText(self.m_label1, "52145612")
	LabelSmoker:setText(self.m_label2, "52145613")
	LabelSmoker:setText(self.m_labelBtn, "140205")
	LabelSmoker:setText(self.m_label3, "9710601")
end

function AmazonAdView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AmazonAdView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AmazonAdView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function AmazonAdView_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function AmazonAdView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Amazon.AmazonAdCell", 1, 4, "AmazonAdCell")
end

function AmazonAdView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AmazonAdView_ui

