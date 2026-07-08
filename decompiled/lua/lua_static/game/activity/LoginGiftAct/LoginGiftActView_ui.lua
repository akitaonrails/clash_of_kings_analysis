----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local LoginGiftActView_ui = class("LoginGiftActView_ui")

--#ui propertys


--#function
function LoginGiftActView_ui:create(owner, viewType, paramTable)
	local ret = LoginGiftActView_ui.new()
	CustomUtility:LoadUi("LoginGiftActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LoginGiftActView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "9461807")
	LabelSmoker:setText(self.m_pLabelTTF99, "9461810")
	LabelSmoker:setText(self.m_pLabelTTF100, "9461811")
	LabelSmoker:setText(self.m_pLabelTTF101, "9461812")
	LabelSmoker:setText(self.m_pLabelTTF98, "190012")
	MarqueeSmoker:setText(self.m_lbGet, "9461809")
end

function LoginGiftActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LoginGiftActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LoginGiftActView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function LoginGiftActView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function LoginGiftActView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function LoginGiftActView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function LoginGiftActView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function LoginGiftActView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function LoginGiftActView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LoginGiftActView_ui

