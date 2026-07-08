----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local COSDonateSoldireInfoView_ui = class("COSDonateSoldireInfoView_ui")

--#ui propertys


--#function
function COSDonateSoldireInfoView_ui:create(owner, viewType, paramTable)
	local ret = COSDonateSoldireInfoView_ui.new()
	CustomUtility:LoadUi("COSDonateSoldireInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function COSDonateSoldireInfoView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "108724")
end

function COSDonateSoldireInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSDonateSoldireInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function COSDonateSoldireInfoView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function COSDonateSoldireInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.activity.CallOfSoldiresAct.COSDonateSoldireInfoCell", 1, 10, "COSDonateSoldireInfoCell")
end

function COSDonateSoldireInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return COSDonateSoldireInfoView_ui

