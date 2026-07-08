

local LibaoMultipleRecordView = class("LibaoMultipleRecordView", PopupBaseView)

function LibaoMultipleRecordView:create( data)
    CCLoadSprite:doResourceByCommonIndex(3,true)
	local view  = LibaoMultipleRecordView.new()
	Drequire("game.activity.LibaoMultiple.LibaoMultipleRecordView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
end

function LibaoMultipleRecordView:initView(data)
    self.ui.m_conditionTitle:setString(getLang("380114"))
    self.ui:setTableViewDataSource("m_tableView", data)

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

        local function touchHandle( eventType, x, y )
        MyPrint("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
    return true
end

function LibaoMultipleRecordView:closeView()
    self:call("closeSelf")
end

function LibaoMultipleRecordView:onTouchBegan(x, y)
    if touchInside(self.ui.m_touchLayer, x, y) == true then
        self.touch = true
    else
        self.touch = false
    end 
    return true
end

function LibaoMultipleRecordView:onTouchMoved(x, y)
    -- body
end

function LibaoMultipleRecordView:onTouchEnded(x, y)
    if touchInside(self.ui.m_touchLayer, x, y) == false and not self.touch then
        self:closeView()
    end     
end


return LibaoMultipleRecordView