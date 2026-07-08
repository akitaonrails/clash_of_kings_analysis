----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local TacticalDepLvUpView_ui = class("TacticalDepLvUpView_ui")

--#ui propertys


--#function
function TacticalDepLvUpView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepLvUpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TacticalDepLvUpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepLvUpView_ui:initLang()
	LabelSmoker:setText(self.m_propLabel, "5600231")
	LabelSmoker:setText(self.m_propValue, "5600168")
	LabelSmoker:setText(self.m_propNext, "5600028")
	LabelSmoker:setText(self.m_labelLimit, "153595")
	LabelSmoker:setText(self.m_goldLabel, "9700218")
	LabelSmoker:setText(self.m_learnLabel, "9700217")
	LabelSmoker:setText(self.m_cancelLabel, "9700218")
end

function TacticalDepLvUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepLvUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepLvUpView_ui:onClickGold(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGold", pSender, event)
end

function TacticalDepLvUpView_ui:onClickLearn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLearn", pSender, event)
end

function TacticalDepLvUpView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TacticalDepLvUpView_ui:onClickShowMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowMore", pSender, event)
end

function TacticalDepLvUpView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function TacticalDepLvUpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepPropInfoCell", 1, 7, "TacticalDepPropInfoCell")
	TableViewSmoker:createView(self, "m_limitTbl", "game.TacticalDeploy.TacticalDepLvUpCell", 1, 7, "TacticalDepLvUpCell")
end

function TacticalDepLvUpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepLvUpView_ui

