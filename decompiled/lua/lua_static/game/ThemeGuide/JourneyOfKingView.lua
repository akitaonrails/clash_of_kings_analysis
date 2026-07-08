--主题导航 列王之旅
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local JourneyOfKingView = class("JourneyOfKingView", function( )
	  return PopupBaseView:create()
end)
local Utils = Drequire('game.formationTrain.utils.Utils')

function  JourneyOfKingView:ctor()
   self.ctrl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
end

function JourneyOfKingView:create()
	local view = JourneyOfKingView.new()
	if not ThemeGuideCtl:loadKingJourneyRes(1,1) then return end
	Drequire("game.ThemeGuide.JourneyOfKingView_ui"):create(view, 0)
	if view:initNode() then return view end
end


 --self.ui.m_sprIcon:setSpriteFrame(CCLoadSprite:call("getSF", config.group_name..".png"))

 
function JourneyOfKingView:initNode( ) 
	self.curIndex = 0
	self:refreshUI(1)
    self:playAction()

    return true
end
function JourneyOfKingView:playAction()
	
	local action2 = cc.FadeIn:create(2)
	local action1 = cc.FadeOut:create(2)
	local sequence = cc.Sequence:create(action1,action2)
	self.ui.m_lbClick:runAction(cc.RepeatForever:create(sequence))
end
function JourneyOfKingView:refreshUI(index)
	if index == self.curIndex then
		return
	end
	
	if not ThemeGuideCtl:loadKingJourneyRes(index,1) then
		return
	end
	--按钮
	local configs = ThemeGuideCtl:getKingsJourneyConfig()
	if configs[index] then
		configs[index].isSelect = true
	end
	if configs[self.curIndex] then
		configs[self.curIndex].isSelect = false
	end
	
	self.curIndex = index
    self.ui:setTableViewDataSource("m_tbIcons",configs)
	--spine
	self.ui.m_lbName:setString(getLang(configs[index].group_name))
	
	--configs[index].bg_spine = "JOKYtlds;animation;0,40;1"
	self.ui.m_nodeAni:removeAllChildren()
	if configs[index].bg_spine then

		
		local v = string.split(configs[index].bg_spine,";")
		local ani = Utils.createSpine( v[1],v[2])
		if ani then
			self.ui.m_nodeAni:addChild(ani)
			ani:setAnimation(0, v[2], v[4] == "1")
			local pos = string.split(v[3],",")
			ani:setPosition(ccp(tonumber(pos[1]),tonumber(pos[2])))
		end
	end

   
	if index == 1 then
		-- body
		self.ui.m_arrowLeftSpr:setVisible(false)
	    self.ui.m_arrowRightSpr:setVisible(true)
	elseif index == #configs then 
		self.ui.m_arrowLeftSpr:setVisible(true)
	    self.ui.m_arrowRightSpr:setVisible(false)
	else 
		self.ui.m_arrowLeftSpr:setVisible(true)
	    self.ui.m_arrowRightSpr:setVisible(true)
	end
end



function JourneyOfKingView:onBtnLeft()
  
	local index = self.curIndex - 1 
	if index < 1 then
		-- body
		return 
	end
	self:refreshUI(index)
end

function JourneyOfKingView:onBtnRight()
	
	local index = self.curIndex + 1 

	local configs = ThemeGuideCtl:getKingsJourneyConfig()
	if index >  #configs then
		-- body
		return 
	end
	
	self:refreshUI(index)
end


function JourneyOfKingView:touchIcon(index)
	if index then
	   local touchIndex = tonumber(index)
	   self:refreshUI(touchIndex)
	end
	
end
function JourneyOfKingView:onBtnCardClick()
	if not ThemeGuideCtl:loadKingJourneyRes(self.curIndex,2) then
		return
	end
	local configs = ThemeGuideCtl:getKingsJourneyConfig()
	local cardsConfig = configs[self.curIndex].cards
    local view = Drequire("game.ThemeGuide.JourneyOfKingCards"):create(cardsConfig,configs[self.curIndex].group_name)
	PopupViewController:addPopupInView(view)
end

function JourneyOfKingView:onEnter( )
    ThemeGuideCtl:getEvent('msg_JourneyOfKingCell_touch'):add(self.touchIcon,self)
	self:setTitleName(getLang("684116"))
end

function JourneyOfKingView:onExit( )
	ThemeGuideCtl:getEvent('msg_JourneyOfKingCell_touch'):remove(self.touchIcon,self)
	ThemeGuideCtl:setLocalKingJourneyCnt()
end
return JourneyOfKingView