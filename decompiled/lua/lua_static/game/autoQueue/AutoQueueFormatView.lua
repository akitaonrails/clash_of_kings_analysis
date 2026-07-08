local AutoQueueFormatView = class("AutoQueueFormatView", PopupBaseView)

function AutoQueueFormatView:create(index)
    local view = AutoQueueFormatView.new(index)
    Drequire("game.autoQueue.AutoQueueFormatView_ui"):create(view, 1)
    if view:initView() then return view end
end

function AutoQueueFormatView:ctor(index)
    self.ctrl = require("game.autoQueue.AutoQueueController").getInstance()
    self.index = index
    -- self.format = 0
    if self.ctrl.format == "" then
        self.format = {"0"}
    else
        local format = splitString(self.ctrl.format, ";")
        self.format = {format[self.index]}
    end
    self.sourceData = {}
end

function AutoQueueFormatView:initView()
    self:setHDPanelFlag(true)

    if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2)
    end
    
    local formationCount = GgetFormationCount()

    --编队大于当前数量移除 vip过期会这样
    local count = #self.format
    for index = count, 1, -1 do
        local formatIndex = atoi(self.format[index])
        if formatIndex > formationCount then
            table.remove(self.format, index)
        end
    end

    local function callback(index) 
        for _, format in ipairs(self.format) do
            if index == atoi(format) then
                return true
            end
        end

        return false
    end

    local function append(index)
        local exist = false
        local pos = 0
        for idx, format in ipairs(self.format) do
            if index == atoi(format) then
                exist = true
                pos = idx
                break 
            end
        end

        if exist then
            table.remove(self.format, pos)
        else
            table.insert(self.format, index)
            while(#self.format > 1) do
                table.remove(self.format, 1)
            end
        end
    end

    local function open(index)
        self:pushPop()

        local dict = CCDictionary:create()
        dict:setObject(CCString:create("MarchFormationView"), "name")
        dict:setObject(CCString:create(tostring(index)), "index")
        LuaController:call("openPopViewInLua", dict)
    end

    self.sourceData = {}
    for index = 1, formationCount, 1 do
        table.insert(self.sourceData, {
            ["index"] = index,
            ["cb"] = callback,
            ["appendCb"] = append,
            ["openCb"] = open,
        })
    end
    
    registerTouchHandler(self)
    return true
end

function AutoQueueFormatView:onEnter()
    self.ui:setTableViewDataSource("m_listTabView", self.sourceData)
end

function AutoQueueFormatView:onExit()
    
end

function AutoQueueFormatView:pushPop()
	self:retain()
    PopupViewController:call("removePopupView", self)
    PopupViewController:call("pushPop", self, true)
    self:release()
end

function AutoQueueFormatView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_bg, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function AutoQueueFormatView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    PopupViewController:call("removePopupView", self)
    self.ctrl:openSet()
end

function AutoQueueFormatView:onClickSave()
    local format = {}
    if self.ctrl.format == "" then
        format = {"0", "0", "0"}
    else
        format = splitString(self.ctrl.format, ";")
        format[self.index] = self.format[1]
    end

    local data = {}
    data.format = table.concat(format, ";")
    self.ctrl:saveData(data)

    PopupViewController:call("removePopupView", self)
    self.ctrl:openSet()
end

return AutoQueueFormatView
