--圣诞特惠主界面
local ChristmasSale2021View = class("ChristmasSale2021View", PopupBaseView)

function ChristmasSale2021View:create()
    local view = ChristmasSale2021View.new()
    CCLoadSprite:call("loadDynamicResourceByName", "57649_face")
 --   Drequire("game.activity.ChristmasSale2021.ChristmasSale2021View_ui"):create(view, 1)
    local winSize = GlobalDataCtr.getContentSizeByCokPayment(view)
	local path = "game.activity.ChristmasSale2021.ChristmasSale2021View_ui"
	GlobalDataCtr.LoadLayerByCokPayment(path,view,1,winSize,66,"m_rootNode")

    if view:initView() then return view end
end

function ChristmasSale2021View:ctor()
    -- self.mainPage = 2
    self.curTag = 1
    self.uiLayers = {}
    self.uiPath = {
        "game.activity.ChristmasSale2021.ChristmasSale2021Gift",
        "game.activity.ChristmasSale2021.ChristmasSale2021Shop",
        "game.activity.ChristmasSale2021.ChristmasSale2021Wheel"
    }
    self.ctrl = require("game.activity.ChristmasSale2021.ChristmasSale2021Ctl").getInstance()
end

function ChristmasSale2021View:initView()
    self.ui.m_titleTxt:setString(getLang(self.ctrl:getActivityNam()))
    self:refreshUI()
    return true
end

function ChristmasSale2021View:refreshUI()
    if not self.uiLayers[self.curTag] then
       local size = self.ui.m_listNode:getContentSize()
        self.uiLayers[self.curTag] = Drequire( self.uiPath[self.curTag]):create(size)
        self.ui.m_listNode:addChild(self.uiLayers[self.curTag])
    end
    -- if self.uiLayers[self.curTag].refreshUI then
    --    self.uiLayers[self.curTag].refreshUI()
    -- end
    for i = 1, 3 do
      self.ui["m_pageBtn"..i]:setEnabled(self.curTag ~= i)
      if self.uiLayers[i] then
         self.uiLayers[i]:setVisible(self.curTag == i)
         self.ui.m_sprBg:setVisible(self.curTag == 3)
      end
    end
end
function ChristmasSale2021View:onClickPage(pSender, event)
    local tag = pSender:getTag()
    if tag < 1 or tag > 3 then
       return
    end
    if self.curTag ~= tag then
        self.curTag = tag
        self:refreshUI()
    end
end
function ChristmasSale2021View:onEnter()
    registerScriptObserver(self, self.refreshUI, "ChristmasSale2021_refresh")
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
        self:updateTime(dt)
            end, 1, false))
      self:updateTime(0)
    
end
function ChristmasSale2021View:onExit()
    unregisterScriptObserver(self, "ChristmasSale2021_refresh")
    self:getScheduler():unscheduleScriptEntry(self.entry)
end
---活动倒计时
function ChristmasSale2021View:updateTime(dt)
	if not self.ctrl.endTime then return end
	 local leftTime = self.ctrl.endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString(getLang("41576279", CC_SECTOA(leftTime)))
	else
		self.ui.m_lbTime:setString(getLang("41576280"))
	end
	
end

return ChristmasSale2021View
