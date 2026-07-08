----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local BeginnerAllianceInfoView_ui = class("BeginnerAllianceInfoView_ui")

--#ui propertys


--#function
function BeginnerAllianceInfoView_ui:create(owner, viewType, paramTable)
	local ret = BeginnerAllianceInfoView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("BeginnerAllianceInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BeginnerAllianceInfoView_ui:initLang()
end

function BeginnerAllianceInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerAllianceInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BeginnerAllianceInfoView_ui:onClickResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResource", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClickProperty(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickProperty", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClickFortune(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFortune", pSender, event)
end

function BeginnerAllianceInfoView_ui:onArrowBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onArrowBtnClick", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick1", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick2", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick3", pSender, event)
end

function BeginnerAllianceInfoView_ui:onClick4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClick4", pSender, event)
end

function BeginnerAllianceInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_btnList", "game.BeginnerStory.alliance.BeginnerAllianceFunCell", 1, 10, "BeginnerAllianceFunCell")
end

function BeginnerAllianceInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BeginnerAllianceInfoView_ui

