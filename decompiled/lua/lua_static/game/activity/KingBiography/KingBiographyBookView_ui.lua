----------------------------
-- Author: Elex
-- Date: 2025-04-24 Thursday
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
local KingBiographyBookView_ui = class("KingBiographyBookView_ui")

--#ui propertys


--#function
function KingBiographyBookView_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyBookView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingBiographyBookView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingBiographyBookView_ui:initLang()
end

function KingBiographyBookView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyBookView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographyBookView_ui:onControlButton111(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton111", pSender, event)
end

function KingBiographyBookView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function KingBiographyBookView_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function KingBiographyBookView_ui:onClickSkill1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill1", pSender, event)
end

function KingBiographyBookView_ui:onClickSkill2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill2", pSender, event)
end

function KingBiographyBookView_ui:onClickSkill3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkill3", pSender, event)
end

function KingBiographyBookView_ui:onClickMenuBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMenuBtn", pSender, event)
end

function KingBiographyBookView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.KingBiography.KingBiographyBookCell", 1, 3, "KingBiographyBookCell")
	TableViewSmoker:createView(self, "m_menuTableView", "game.activity.KingBiography.KingBiographyBookTabCell", 1, 5, "KingBiographyBookTabCell")
end

function KingBiographyBookView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingBiographyBookView_ui

