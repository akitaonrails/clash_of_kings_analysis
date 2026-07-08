local integrateSciDescCell = class("integrateSciDescCell", cc.Layer) 

function integrateSciDescCell:ctor(info, idx)
    self.nodes = {}
    self.icons = {}
    self.texts = {}
    self:initNodes()
    self:refreshCell(info, idx)
end

function integrateSciDescCell:initNodes()
    local start = 100
    local adjust = 68
    for index = 1, 3 do
        local node = cc.Node:create()

        local scale9 = CCLoadSprite:call('createScale9Sprite', 'technology_02.png')
        local bg1 = CCControlButton:create(scale9)
        local bg2 = CCLoadSprite:createSprite("technology_01.png")
        local icon = CCLoadSprite:createSprite("temp_icon.png")
        local text = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(168, 0))
        node:addChild(bg1)
        bg1:addChild(bg2)
        bg1:addChild(icon)
        node:addChild(text)
        node:setPosition(start, 68)
        node:setScale(0.8)

        bg1:setSwallowsTouches(false)
        bg1:setPreferredSize(cc.size(222, 222))
        bg1:setPositionY(adjust)
        bg2:setPosition(111, 111)
        icon:setPosition(111, 111)
        text:setPositionY(-adjust)
        text:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)

        start = start + 200

        table.insert(self.nodes, node)
        table.insert(self.icons, icon)
        table.insert(self.texts, text)

        self:addChild(node)

        local function callback() self:onClickSci(index) end
        bg1:addHandleOfControlEvent(callback, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    end

    registerTouchHandler(self)
end

function integrateSciDescCell:refreshCell(info, idx)
    self.info = info

    local cnt = table.getn(info)
    for index = 1, cnt do
        self.nodes[index]:setVisible(true)
    end

    for index = cnt + 1, 3 do
        self.nodes[index]:setVisible(false)
    end

    for index, data in ipairs(info) do
        local icon = CCCommonUtilsForLua:getPropByIdGroup("scienceType", data.type, "icon")
        local name = CCCommonUtilsForLua:getPropByIdGroup("scienceType", data.type, "name")
        
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(icon .. ".png")
        if not sf then
            sf = CCLoadSprite:call("loadResource", "temp_icon.png")
        end

        self.icons[index]:setSpriteFrame(sf)
        self.texts[index]:setString(getLang(name))
    end
end

function integrateSciDescCell:onClickSci(index)
    local sciences = self.info[index].sciences
    self.info[index].cb(self.info[index].type, self.info[index].sciences)
end

return integrateSciDescCell