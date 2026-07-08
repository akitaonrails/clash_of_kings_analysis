--天降烂漫 滑动的新闻  

local FestivalActivitiesRomanceInSkyNews = class("FestivalActivitiesRomanceInSkyNews",cc.Node)
---每条数据
local FestivalActivitiesRomanceInSkyNewsItem = class("FestivalActivitiesRomanceInSkyNewsItem",cc.Node)



function FestivalActivitiesRomanceInSkyNews:ctor(data)
    
	  self.data = data
end

function FestivalActivitiesRomanceInSkyNews:create(data)
	local node = FestivalActivitiesRomanceInSkyNews.new(data)
	if node:initNode() then return node end
	return nil
end



function FestivalActivitiesRomanceInSkyNews:initNode()	
    if not self.data then
    	return
    end
    if not self.data.parent then
    	return
    end
    self.data.parent:removeAllChildren()

	local  scrollView = cc.ScrollView:create()
	local viewSize = self.data.parent:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self:addChild(scrollView)
   

    local layer = cc.Node:create()

    local posY = 0
    for i = 1,#self.data.list do
    	local itemData = self.data.list[i]
    	itemData.width = viewSize.width
    	local newsItem = FestivalActivitiesRomanceInSkyNewsItem:create(itemData)
    	layer:addChild(newsItem)
    	newsItem:setPositionY(posY)
    	posY = posY + newsItem:getSize().height
    end
    layer:setContentSize(cc.size(viewSize.width,posY))
    scrollView:addChild(layer)
    scrollView:setContentSize(layer:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - layer:getContentSize().height))
    self.data.parent:addChild(self)

    return true

end

---------------------------------------

function FestivalActivitiesRomanceInSkyNewsItem:create(info)
    local node = FestivalActivitiesRomanceInSkyNewsItem.new(info)
    if node:initNode(info) then
        return node
    end
    return nil
end
function FestivalActivitiesRomanceInSkyNewsItem:initNode( info )
	-- body
    self.info = info
     local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

	local text = info.text and  info.text or ""
	
    self.desLabel = cc.Label:createWithSystemFont(text, "Helvetica", 16, cc.size(info.width,0))
    self.desLabel:setAnchorPoint(cc.p(0,0))
	self.desLabel:setColor(cc.c3b(250, 222, 140))
	self:addChild(self.desLabel)
   
    
	if info.endTime and tonumber(info.endTime) > getTimeStamp() then
		---需要倒计时
	   if self.entry then
          self:getScheduler():unscheduleScriptEntry(self.entry)
          self.entry = nil
        end   
       self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
            self:onUpdate(dt)
           end, 1, false))
       self:onUpdate(0)
	
	end
  
	return true
end

function FestivalActivitiesRomanceInSkyNewsItem:onUpdate(dt)
    local leftTime = self.info.endTime - getTimeStamp()
    if leftTime > 0 then
       self.desLabel:setString(getLang(self.info.dialog)..CC_SECTOA(leftTime))
    else
       
        self:getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
        self.desLabel:setString(getLang(self.info.dialog).."00:00:00")     
       
    end
end
function FestivalActivitiesRomanceInSkyNewsItem:getSize( ... )
	-- body
    return self.desLabel:getContentSize()
end
function FestivalActivitiesRomanceInSkyNewsItem:onEnter()
  
end

function FestivalActivitiesRomanceInSkyNewsItem:onExit()	
      if self.entry then
           self:getScheduler():unscheduleScriptEntry(self.entry)
           self.entry = nil
        end   
end 

return FestivalActivitiesRomanceInSkyNews