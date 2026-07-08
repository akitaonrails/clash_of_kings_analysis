----------------------------
-- Author: Elex
-- Date: 2022-07-14 Thursday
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
local ReturnActGuideTask_ui = class("ReturnActGuideTask_ui")

--#ui propertys


--#function
function ReturnActGuideTask_ui:create(owner, viewType, paramTable)
	local ret = ReturnActGuideTask_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("ReturnActGuideTask.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReturnActGuideTask_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52247452")
	LabelSmoker:setText(self.m_lb2, "52247453")
	LabelSmoker:setText(self.m_lb7, "52247454")
	LabelSmoker:setText(self.m_lb6, "52247459")
	MarqueeSmoker:setText(self.m_lb4, "52247455")
	MarqueeSmoker:setText(self.m_lb5, "52247456")
end

function ReturnActGuideTask_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActGuideTask_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReturnActGuideTask_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function ReturnActGuideTask_ui:onClickBtnQuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnQuit", pSender, event)
end

function ReturnActGuideTask_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.SignGiftAct.SignGiftActRewardCell", 0, 10, "SignGiftActRewardCell")
end

function ReturnActGuideTask_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReturnActGuideTask_ui

