local integrateTowerDescCell = class("integrateTowerDescCell", cc.Layer) 

function integrateTowerDescCell:ctor(info, idx)
    self.nodes = {}
    self.icons = {}
    self.texts = {}
    self:initNodes()
    self:refreshCell(info, idx)
end

function integrateTowerDescCell:initNodes()
    local start = 100
    local adjust = 68
    for index = 1, 3 do
        local node = cc.Node:create()

        local scale9 = CCLoadSprite:call('createScale9Sprite', 'blankFrame.png')
        local bg1 = CCControlButton:create(scale9)
        local icon = CCLoadSprite:createSprite("temp_icon.png")
        local text = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(168, 0))
        node:addChild(bg1)
        bg1:addChild(icon)
        node:addChild(text)
        node:setPosition(start, 68)
        node:setScale(0.8)

        bg1:setSwallowsTouches(false)
        bg1:setPreferredSize(cc.size(163, 200))
        bg1:setPositionY(adjust)
        icon:setPosition(81.5, 100)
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

function integrateTowerDescCell:refreshCell(info, idx)
    self.info = info

    local cnt = table.getn(info)
    for index = 1, cnt do
        self.nodes[index]:setVisible(true)
    end

    for index = cnt + 1, 3 do
        self.nodes[index]:setVisible(false)
    end

    for index, data in ipairs(info) do
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(data.icon .. ".png")
        if not sf then
            sf = CCLoadSprite:call("loadResource", "book_build.png")
        end

        self.icons[index]:setSpriteFrame(sf)
        self.texts[index]:setString(getLang(data.name))
    end
end

function integrateTowerDescCell:onClickSci(index)
    self.info[index].cb(self.info[index])
end

return integrateTowerDescCell