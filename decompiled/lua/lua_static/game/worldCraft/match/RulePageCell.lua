local RulePageCell = class("RulePageCell",cc.TableViewCell)

function RulePageCell:ctor(data, index, listViewSize)
    self.ruleSp = CCLoadSprite:call("createSprite", "")
    self.ruleSp:setAnchorPoint(ccp(0, 0))
    self.listViewSize = listViewSize
    self:addRuleContent()
    self:addChild(self.ruleSp)
    self:refresh(data)
end

function RulePageCell:refresh(data)
    if not string.isNilOrEmpty(data.picture) then
        self.ruleSp:setVisible(true)
        self.scrollView:setVisible(false)
        local sf = CCLoadSprite:call("loadResource", data.picture .. ".png")
        if sf then
            self.ruleSp:setSpriteFrame(sf)
            if self.listViewSize ~= nil
               and self.ruleSp:getContentSize().height < self.listViewSize.height then
                self.ruleSp:setPositionY((self.listViewSize.height - self.ruleSp:getContentSize().height)/2)
            end
        end
    else
        self.ruleSp:setVisible(false)
        self.scrollView:setVisible(true)
        self.ruleContent:setString(getLang(data.dialog))
        self.scrollView :setContentSize(self.ruleContent:getContentSize())
        self.scrollView :setContentOffset(cc.p(0, self.ruleViewSize.height - self.ruleContent:getContentSize().height))
    end
    
end

function RulePageCell:addRuleContent()
    local viewSize = self.listViewSize
    self.ruleViewSize = CCSize(viewSize.width-100, viewSize.height-40)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ruleViewSize)
    scrollView:setPosition(CCPoint(50,20))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(self.ruleViewSize.width,0))
    ruleContent:setColor(cc.c3b(236, 220, 170))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, self.ruleViewSize.height - ruleContent:getContentSize().height))
    self.ruleContent = ruleContent
    self.scrollView = scrollView
end

return RulePageCell