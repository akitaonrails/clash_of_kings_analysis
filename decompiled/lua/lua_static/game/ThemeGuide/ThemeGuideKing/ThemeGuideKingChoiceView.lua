 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')

local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()

local ButtonSmoker = Drequire("Editor.ButtonSmoker")

local ThemeGuideKingChoiceView = class("ThemeGuideKingChoiceView", function( )
   return PopupBaseView:create()
end)


function ThemeGuideKingChoiceView:create(isGuide)
 
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing3_face")

	self.isGuide = isGuide --是否通过引导进入选择界面
	local view = ThemeGuideKingChoiceView.new()

	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideKingChoiceView.ccbi",0,nil,true,{"onControlButton1","onControlButton2","onControlButton3","onClickCancel"})
	if view:initNode() then return view end
end

function  ThemeGuideKingChoiceView:ctor()

end




function ThemeGuideKingChoiceView:initNode( ) 
     

	ButtonSmoker:setText(self.ui.m_pControlButton1, "684607")
	ButtonSmoker:setText(self.ui.m_pControlButton2, "684607")
	ButtonSmoker:setText(self.ui.m_pControlButton3, "684607")
	ButtonSmoker:setText(self.ui.m_btnCancel, "684617")

	

	self.heroIds = ThemeGuideKingCtl:getHeroId()
	self.choiceData = ThemeGuideKingCtl:getChoiceData()
	self:refreshUI()

	return true
	
end


function ThemeGuideKingChoiceView:refreshUI()
 
    
    
	for index = 1, #self.heroIds do 
     
		local key = self. heroIds[index]
		local data = self.choiceData[key]
	--	local m_pSpriteName =  data.pic.. ".png" 
		-- local picFrame = CCLoadSprite:call("getSF", m_pSpriteName)

		-- if picFrame then
		-- -- body
		-- 	self.ui["m_pSprite"..index]:setSpriteFrame(picFrame)
			
		-- end 
		self.ui["m_pMarquee"..index]:setString(getLang(data.name))
		
	end 
end

function ThemeGuideKingChoiceView:onClickCancel()

   	
  --  self:call("closeSelf")
  PopupViewController:call("removePopupView", self)
  if self.isGuide then --发送消息
	-- body 
	gNotifierCenter:trigger("msg_playGuide")

  end
	

end

function ThemeGuideKingChoiceView:onControlButton1() --
   
	self:gotoDonateView(1)
 
end


function ThemeGuideKingChoiceView:onControlButton2()
   
	self:gotoDonateView(2)
 
end
function ThemeGuideKingChoiceView:onControlButton3()
   
	self:gotoDonateView(3)
 
end

function ThemeGuideKingChoiceView:gotoDonateView(type)
    
	local key =  ThemeGuideKingCtl:getHeroId(type)
	local _guideId = ThemeGuideKingCtl:getAfterChoice()[key]

	PopupViewController:call("removePopupView", self)
	if self.isGuide then --发送消息
		-- body 
		gNotifierCenter:trigger("msg_playGuide",{guideId = _guideId,choseId = type})
	else 

		ThemeGuideKingCtl:requestTGKNpcChose(key)
       
	end
	
end 

function ThemeGuideKingChoiceView:onEnter( )
	
end


function ThemeGuideKingChoiceView:onExit( )

	
end

function ThemeGuideKingChoiceView:onCleanup()

 
end


return ThemeGuideKingChoiceView
