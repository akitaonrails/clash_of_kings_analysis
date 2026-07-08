--@Description: 
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-08 14:06:20

local KnightQAScoreNode = class("KnightQAScoreNode",cc.Node)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")

function KnightQAScoreNode:ctor(ctl,viewSize)
    utils.getExtendClass( "Template_ui" ):create(self,"KnightQAScoreNode.ccbi",0,viewSize,true,{"onClickBeganBtn", "onClickAd"})
    self.adCtl = require("game.controller.LuaAdController").getInstance()
    self:initNode(ctl)
end

function KnightQAScoreNode:initNode(ctl )
    self.ctl = ctl
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_beganBtn, getLang("681943"))--681943=开始
   
    self.ui.m_beganBtn:setEnabled(self.ctl:checkOpen())
    if not self.ctl:checkOpen() then
        self.ui.m_timeLabel:setString(getLang("45000723"))
     end

     self.adCtl:initAd(AD_TYPE.KNIGHT_QUESTION)
     self.adCtl:getData({AD_TYPE.KNIGHT_QUESTION})
end
function KnightQAScoreNode:refreshView( )
    local times = 0
    if self.ctl.data then
        times = math.max(self.ctl.data.joinLimit - self.ctl.data.joinTime ,0)
    end
    self.ui.m_leftTimes:setString(getLang("681941",times))
    self.ui.m_beganBtn:setEnabled(times > 0)
end
function KnightQAScoreNode:onClickBeganBtn( )
    self.ctl:openMainView()
end
function KnightQAScoreNode:onEnter()
    self:registerUpdate()
    registerScriptObserver(self, self.refreshView, KnightActConstData.NOTIFI.updatePanelData) 
end
function KnightQAScoreNode:onExit()
    self:unregisterUpdate()
    unregisterScriptObserver(self, KnightActConstData.NOTIFI.updatePanelData) 
end

function KnightQAScoreNode:registerUpdate( )
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update()
  end
  
  function KnightQAScoreNode:unregisterUpdate( )
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
  end
  
  function KnightQAScoreNode:update(t)
      local lessTime = self.ctl:getEndTime() - getTimeStamp()
      if lessTime >= 0 then
          self:updateAd()
          self.ui.m_timeLabel:setString(getLang("45000722",CC_SECTOA(lessTime)))
      else
        --   self:unregisterUpdate()
          self.ui.m_nodeAd:setVisible(false)
          self.ui.m_timeLabel:setString(getLang("45000723"))
      end
  end

  function KnightQAScoreNode:updateAd()
    local stage = require("game.knightActivity.KnightActivityController"):getInstance():getStage()
    --只有训练期才可以看广告加次数
    if stage ~= 1 then return end

	local _offset = self.adCtl:getNextAdStamp() - getTimeStamp()

	local _adNormal = self.adCtl:getDataByTypes(AD_TYPE.KNIGHT_QUESTION)
	if _adNormal and _adNormal.open > 0 and _adNormal.cur < _adNormal.max then
		self.ui.m_nodeAd:setVisible(true)
		self.ui.m_btnAd:setEnabled(_offset <= 0)
		if _offset > 0 then
			self.ui.m_labelAd:setString(format_time(_offset))
		else
			self.ui.m_labelAd:setString(string.format('%d/%d', _adNormal.max - _adNormal.cur, _adNormal.max))
		end
	else
		self.ui.m_nodeAd:setVisible(false)
	end
end

function KnightQAScoreNode:onClickAd()
    self.adCtl:playVideo(AD_TYPE.KNIGHT_QUESTION)
end

return KnightQAScoreNode