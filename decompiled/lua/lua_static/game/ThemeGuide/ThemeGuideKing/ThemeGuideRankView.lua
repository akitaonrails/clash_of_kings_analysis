 --主题导航 敦煌


local Utils = Drequire('game.formationTrain.utils.Utils')
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local  ThemeGuideKingCtl = require("game.ThemeGuide.ThemeGuideKing.ThemeGuideKingCtl").getInstance()

local ThemeGuideRankView = class("ThemeGuideRankView", function( )
   return PopupBaseView:create()
end)



-- 35366081
-- 35366082
-- 35366083
local rankConfig = {}

rankConfig["1"] = {name = "TGKRank_35366081",id = "35366081"}
rankConfig["2"] = {name = "TGKRank_35366083",id = "35366083"}
rankConfig["3"] = {name = "TGKRank_35366082",id = "35366082"}

--新手引导线写死

function ThemeGuideRankView:create()
	local view = ThemeGuideRankView.new()
    
	CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ThemeGuideKing2_face")
	
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideRankView.ccbi",0,nil,true,{"onClickButton1","onClickButton2","onClickButton3"})
	if view:initNode(guideId) then return view end
end

function  ThemeGuideRankView:ctor()

end




function ThemeGuideRankView:initNode() 

	self:setTitleName(getLang("684603"))
    
	ButtonSmoker:setText(self.ui.m_btn1, "684599")
	ButtonSmoker:setText(self.ui.m_btn2, "684598")
	ButtonSmoker:setText(self.ui.m_btn3, "684597")
	
	self:updateRankButton(1)
	self:updateRankLayer(1)
	return true
	
end

function ThemeGuideRankView:updateRankButton(rankType)

	self.ui.m_btn1:setEnabled(not (rankType== 1))
	self.ui.m_btn2:setEnabled(not (rankType== 2))
	self.ui.m_btn3:setEnabled(not (rankType== 3))
end 

function ThemeGuideRankView:onClickButton1( )
  
	self:updateRankButton(1)
	self:updateRankLayer(1)
end

function ThemeGuideRankView:onClickButton2( )

	self:updateRankButton(2)
	self:updateRankLayer(2)
end

function ThemeGuideRankView:onClickButton3( )
	
	self:updateRankButton(3)
	self:updateRankLayer(3)
end


function ThemeGuideRankView:updateRankLayer(rankType)
    
	local heroids = ThemeGuideKingCtl:getHeroId()
	local npcId = heroids[rankType]
	self.ui.m_rankNode:removeAllChildren()

	local params = rankConfig[tostring(rankType)]
	params.viewSize = self.ui.m_rankNode:getContentSize()
	params.npcId = npcId
	local CommonRankRealTimeView = Drequire("game.ThemeGuide.ThemeGuideKing.TGKRankView")
	local rankView = CommonRankRealTimeView:create(params)
	if rankView then
		self.ui.m_rankNode:addChild(rankView)
	end
	self.heroData = ThemeGuideKingCtl:getHeroScoreData()

	self.heroData1 = ThemeGuideKingCtl:getChoiceData()
	self.ui.m_pLabelName:setString(getLang(self.heroData[npcId].name))

	self:updateHeroImg(self.heroData1[npcId].pic)
end 

function ThemeGuideRankView:updateHeroImg(pic)

    local picFrame = CCLoadSprite:call("getSF", pic..".png")
    self.ui.m_pSpriteNpc:setSpriteFrame(picFrame)
end 

function ThemeGuideRankView:onEnter( )

end


function ThemeGuideRankView:onExit( )
 --刷新总入口icon小红点

	
	
end


return ThemeGuideRankView
