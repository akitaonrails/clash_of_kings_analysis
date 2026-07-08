local CalendarActivityDetailView = class("CalendarActivityDetailView", function()
    return PopupBaseView:create()
end)



function CalendarActivityDetailView:ctor(actId)
   self.actId = actId
end
   

function CalendarActivityDetailView:create(actId)
    local view = CalendarActivityDetailView.new(actId)
    Drequire("game.activity.calendar.CalendarActivityDetailView_ui"):create(view, 0)
    if view:initView() then return view end
end
function CalendarActivityDetailView:onEnter()
   
end
function CalendarActivityDetailView:onExit()
  
end

function CalendarActivityDetailView:initView()
    local name = CCCommonUtilsForLua:getPropByIdGroup("activity_panel",self.actId ,"name")
    self.ui.m_titleTTF:setString(getLang(name)) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_JoinBtn, getLang("9440014"))   

    --创建 描述
     local desc =  CCCommonUtilsForLua:getPropByIdGroup("activity_panel",self.actId ,"desc_info")

     local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_nodeDesc:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_nodeDesc:addChild(scrollView)  

    local desLabel = cc.Label:createWithSystemFont(getLang(desc), "Helvetica", 22, cc.size(viewSize.width,0))
    desLabel:setColor(cc.c3b(255, 255, 255))
    scrollView:addChild(desLabel)    

    scrollView:setContentSize(desLabel:getContentSize())
   scrollView:setContentOffset(cc.p(0, viewSize.height - desLabel:getContentSize().height))

    ---刷新奖励数据
    local items = {}

    local  itemIDStr = CCCommonUtilsForLua:getPropByIdGroup("activity_panel",self.actId ,"item")
    if itemIDStr ~= "" then
        local itemIDs = string.split(itemIDStr,";")
        for i=1,#itemIDs do
            local itemData = {}
            itemData.quiz = true
            itemData.type = 0
            itemData.itemId = itemIDs[i]      
            itemData.num = 1
            table.insert(items,itemData)           
        end
    end  

    self.ui:setTableViewDataSource("m_listTableView", items)

    registerTouchHandler(self)
    return true
end

function CalendarActivityDetailView:onCloseButtonClick()
    
    PopupViewController:call("removePopupView", self)
end

function CalendarActivityDetailView:onClickJoin()
    if  self.actId ~= "-1" then
        --跳转详情界面
        self:onCloseButtonClick()
        ActivityController.getInstance():shouActUIById(self.actId)
    end
    
  
end




return CalendarActivityDetailView