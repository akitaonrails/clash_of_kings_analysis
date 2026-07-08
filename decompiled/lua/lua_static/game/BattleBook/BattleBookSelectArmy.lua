--战技书 选择兵种
local  BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")
local BattleBookSelectArmy = class("BattleBookSelectArmy", function( )
	  return PopupBaseView:create()
end)

function  BattleBookSelectArmy:ctor()
    
end


function BattleBookSelectArmy:create(armyType,callBack,bookUuid)
	local view = BattleBookSelectArmy.new()
	Drequire("game.BattleBook.BattleBookSelectArmy_ui"):create(view, 0)
	if view:initNode(armyType,callBack,bookUuid) then return view end
end

function BattleBookSelectArmy:initNode(armyType,callBack,bookUuid) 
    self.selectArmyType = armyType or 1
	self.callBack = callBack
	self.bookUuid = bookUuid
	--添加选中特效
	BattleBookCtl:addSpine("BattleBookSelect","xuanzhong",self.ui.m_nodeSelect)
	self.ui.m_nodeSelect:setPosition(self.ui["m_node".. self.selectArmyType]:getPosition())
	return true
end

function BattleBookSelectArmy:onClickBtn(pSender, event)
	local tag = pSender:getTag()
	if tag ~= self.selectArmyType then
		self.selectArmyType = tag
		self.ui.m_nodeSelect:setPosition(self.ui["m_node"..tag]:getPosition())
	end
end
function BattleBookSelectArmy:onClickBtnOK()
	if  self.bookUuid == "" then
		--没创建战技书,直接查看
		if self.callBack then
			self.callBack( self.selectArmyType)
		end
		self:onClickClose()
	else
		--战技书已经创建，二次确认是否更换兵种
        local function confirm()
			BattleBookCtl:reqChangeArmy(self.bookUuid,self.selectArmyType)
			if self.callBack then
				self.callBack( self.selectArmyType)
			end
		    self:onClickClose()
		end
		YesNoDialog:call("showYesNoFun",getLang("362017"),cc.CallFunc:create(confirm),getLang("101274"), nil, getLang("cancel_btn_label"))
	end
end
function BattleBookSelectArmy:onClickClose()
	PopupViewController:call("removePopupView", self)
end
function BattleBookSelectArmy:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("361029"))
	PopupViewController:addPopupView(view)
end
function BattleBookSelectArmy:onEnter( )
    self:setTitleName(getLang("684116"))
end
function BattleBookSelectArmy:onExit( )
end
return BattleBookSelectArmy
