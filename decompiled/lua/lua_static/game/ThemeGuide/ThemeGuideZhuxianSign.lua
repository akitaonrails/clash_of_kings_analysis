--主题导航 签到打卡界面
local  ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuideZhuxianSign = class("ThemeGuideZhuxianSign", function( )
	  return PopupBaseView:create()
end)
function  ThemeGuideZhuxianSign:ctor()
end
function ThemeGuideZhuxianSign:create(zhuxianConfig)
	local view = ThemeGuideZhuxianSign.new()
	utils.getExtendClass( "Template_ui" ):create(view,"ThemeGuideZhuxianSign.ccbi",0,nil,true,{"onClickBtnReward"})
	if view:initNode(zhuxianConfig) then return view end
end


function ThemeGuideZhuxianSign:initNode(zhuxianConfig) 

	self:registerTouch()
    tolua.cast(self.ui.m_nodeItem1, "cc.ScrollView")
	self.zhixianId = zhuxianConfig.id
	self.rewardId = zhuxianConfig.rewardid
    self.ui.m_lbName:setString(getLang(zhuxianConfig.card_name or zhuxianConfig.journey_card_name ))
	self.ui.m_lbDesc:setString(getLang(zhuxianConfig.story or zhuxianConfig.activity_desc or zhuxianConfig.journey_card_desc))
    self.ui.m_btnReward:setVisible( zhuxianConfig.rewardid ~= nil)
    if  zhuxianConfig.rewardid then
        local zhuxianSign = ThemeGuideCtl:getZhuxianSign()
        self.ui.m_btnReward:setEnabled(not zhuxianSign[zhuxianConfig.id])
        self:getRewardBack()
        local text = zhuxianSign[zhuxianConfig.id] and "684119" or "9461057"
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang(text))
    end
	
    return true
end
function ThemeGuideZhuxianSign:getRewardBack(ref)
	if not self.rewardId or self.rewardId == "" then return end
    if ref and ref:getCString() ~= self.rewardId then
        return
    end
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData",self.rewardId)
	else
        local rewardData = arrayToLuaTable(reward)

        dump(rewardData,"@@@rewardData")
		if not table.isNilOrEmpty(rewardData) then
            
            local cclayer = CCLayer:create()
            local  count = #rewardData
            local  width = 90 * count + 10
            
            cclayer:setContentSize(cc.size(90 * count,80))
            for index = 1,count do
                -- body
                local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
                item:refreshCell(rewardData[index])
                item:setPositionX(90* (index-1))
                cclayer:addChild(item)
            end
            local viewSize = self.ui.m_nodeItem1:getViewSize()
            cclayer:setPositionX(viewSize.width/2 - width/2)
            cclayer:setAnchorPoint(cc.p(0.5,0.5))
            self.ui.m_nodeItem1:addChild(cclayer)
                -- body
                
                if width < viewSize.width then
                    self.ui.m_nodeItem1:setTouchEnabled(false)
                else
                    self.ui.m_nodeItem1:setTouchEnabled(true)
                end
          
        end
    end
end
function ThemeGuideZhuxianSign:onClickBtnReward()
	self.ui.m_btnReward:setEnabled(false)
	ThemeGuideCtl:reqSign(self.zhixianId)
end
function ThemeGuideZhuxianSign:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        end
     end
     self.ui.m_layerTouch:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(true)
end
function ThemeGuideZhuxianSign:onTouchBegan( x,y )
    if  self.ui.m_layerTouch:isVisible(true) and not touchInside( self.ui.m_layerTouch, x, y) then
        PopupViewController:call("removePopupView", self)
        return true
    end
    return false

end
function ThemeGuideZhuxianSign:onEnter( )
	registerScriptObserver(self, self.getRewardBack, "MSG_GET_REWARD_DETAIL_BACK")
end
function ThemeGuideZhuxianSign:onExit( )
	unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end
return ThemeGuideZhuxianSign