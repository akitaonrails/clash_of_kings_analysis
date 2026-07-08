--战技书 选择兵种
local  BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")
local TagSelectPopUp = class("TagSelectPopUp", function( )
	  return PopupBaseView:create()
end)

function  TagSelectPopUp:ctor()
    
end


function TagSelectPopUp:create(armyType,callBack,bookUuid,tagIndex)
	local view = TagSelectPopUp.new()
	Drequire("game.CommonPopup.TagSelectPopUp_ui"):create(view, 0)
	if view:initNode(armyType,callBack,bookUuid,tagIndex) then return view end
end

function TagSelectPopUp:initNode(armyType,callBack,bookUuid,tagIndex) 
    self.selectArmyType = armyType or 1
	self.m_tag = tagIndex
	self.callBack = callBack
	self.bookUuid = bookUuid
	--添加选中特效
	BattleBookCtl:addSpine("BattleBookSelect","xuanzhong",self.ui.m_nodeSelect)
	self.ui.m_nodeSelect:setPosition(self.ui["m_node".. self.m_tag]:getPosition())
	return true
end

function TagSelectPopUp:onClickBtn(pSender, event)
	local tag = pSender:getTag()
	if tag ~= self.m_tag then
		self.m_tag = tag
		self.ui.m_nodeSelect:setPosition(self.ui["m_node"..tag]:getPosition())
	end
end
function TagSelectPopUp:onClickBtnOK()
	
	if self.callBack then
		local id = 0
		local xmlData = CCCommonUtilsForLua:getGroupByKey('filter_tag')
		for _,v in pairs(xmlData) do
			if tonumber(v.type) == self.selectArmyType and tonumber(v.index) == self.m_tag then
				id = v.id
				break
			end
		end

		self.callBack( id)
		self:onClickClose()
	end
	
end
function TagSelectPopUp:onClickClose()
	PopupViewController:call("removePopupView", self)
end
function TagSelectPopUp:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("361029"))
	PopupViewController:addPopupView(view)
end
function TagSelectPopUp:onEnter( )
    self:setTitleName(getLang("684116"))
end
function TagSelectPopUp:onExit( )
end
return TagSelectPopUp
