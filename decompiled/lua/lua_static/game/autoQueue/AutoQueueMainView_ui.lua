----------------------------
-- Author: Elex
-- Date: 2021-03-18 Thursday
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
local AutoQueueMainView_ui = class("AutoQueueMainView_ui")

--#ui propertys


--#function
function AutoQueueMainView_ui:create(owner, viewType, paramTable)
	local ret = AutoQueueMainView_ui.new()
	CustomUtility:LoadUi("AutoQueueMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AutoQueueMainView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "681264")
	LabelSmoker:setText(self.m_pLabel1, "681266")
	LabelSmoker:setText(self.m_pLabelTTF30, "681267")
	LabelSmoker:setText(self.m_pLabel2, "681270")
	LabelSmoker:setText(self.m_pLabelTTF62, "681273")
	LabelSmoker:setText(self.m_pLabelTTF63, "681273")
	LabelSmoker:setText(self.m_pLabelTTF64, "681273")
	LabelSmoker:setText(self.m_qLabel, "681289")
	LabelSmoker:setText(self.m_forceText, "681318")
	LabelSmoker:setText(self.m_pLabel21, "681274")
	LabelSmoker:setText(self.m_autoDescLabel, "681319")
	ButtonSmoker:setText(self.m_pControlButton243, "681273")
	ButtonSmoker:setText(self.m_beginBtn, "681277")
	ButtonSmoker:setText(self.m_closeBtn, "681278")
end

function AutoQueueMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AutoQueueMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AutoQueueMainView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function AutoQueueMainView_ui:onClickSubLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubLeft", pSender, event)
end

function AutoQueueMainView_ui:onClickSubRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSubRight", pSender, event)
end

function AutoQueueMainView_ui:onClickAddLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddLeft", pSender, event)
end

function AutoQueueMainView_ui:onClickAddRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddRight", pSender, event)
end

function AutoQueueMainView_ui:onClickFormat1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormat1", pSender, event)
end

function AutoQueueMainView_ui:onClickFormat2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormat2", pSender, event)
end

function AutoQueueMainView_ui:onClickFormat3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormat3", pSender, event)
end

function AutoQueueMainView_ui:onClickFormat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormat", pSender, event)
end

function AutoQueueMainView_ui:onClickForce(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickForce", pSender, event)
end

function AutoQueueMainView_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function AutoQueueMainView_ui:onClickBegin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBegin", pSender, event)
end

function AutoQueueMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function AutoQueueMainView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function AutoQueueMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.autoQueue.AutoQueueMainCell", 0, 3, "AutoQueueMainCell")
end

function AutoQueueMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AutoQueueMainView_ui

