local BlindBoxListViewCell = class("BlindBoxListViewCell", function()
    return cc.Layer:create()
end)

function BlindBoxListViewCell:initCell()
    self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
    
    local viewSize =  self.ui.m_maskCom:getContentSize()
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:setContentSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(false)
    scrollView:setBounceable(false)
    self.ui.m_maskCom:addChild(scrollView)
    self.m_scrollView = scrollView
end

function BlindBoxListViewCell:create()
    local view = BlindBoxListViewCell.new()
    Drequire("game.activity.BlindBox.BlindBoxListViewCell_ui"):create(view, 0)
    view:initCell()
    return view
end

function BlindBoxListViewCell:refreshCell(data, index)
    self.m_info = data

    self.ui.m_lbName:setString(self.ctrl:getCellName(data.name))
    self.ui.m_spNew:setVisible(data.isNew)
    self.ui["m_spBg"..data.name]:setVisible(true)
    self.ui.m_spHide:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_list_"..data.name.."_hide.png"))
    local num = 0
    self.m_scrollView:getContainer():removeAllChildren()
    local array = {{pool = data.commonPool, name="m_nodeCm"},{pool = data.specialPool, name="m_nodeSp"}}
    for k,value in ipairs(array) do
        for i,v in ipairs(value.pool) do
            local reward = GlobalData:call("getCachedRewardData", tostring(v.rewardId))
            local rewardData = arrayToLuaTable(reward)
            if not table.isNilOrEmpty(rewardData) then
                local reward = rewardData[1]
                local icon = self.ui.m_speIcon
                if value.name == "m_nodeCm" then
                    icon = CCLoadSprite:createSprite()
                    self.ui[value.name..i]:removeAllChildren()
                    local x, y = self.ui[value.name..i]:getPosition()
                    icon:setPosition(cc.p(x, y))
                    local frame = self.ctrl:setCellAvatar(reward.value.id)
                    icon:setSpriteFrame(frame)
                    self.m_scrollView:addChild(icon)
                else
                    self.ui.m_speIcon:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_list_icon_"..data.name..".png"))
                end
                CCCommonUtilsForLua:call("setSpriteGray", icon,  not v.isOpen)
                if v.isOpen then
                    num = num + 1
                end
            end
        end
    end
    self.ui.m_lbCount:setString(num.."/10")
    -- self.ui.m_lbName:setString(getLang(data.desName))
end

function BlindBoxListViewCell:onClickBox()
    local view = Drequire("game.activity.BlindBox.BlindBoxMainNewView"):create(self.m_info)
    PopupViewController:addPopupInView(view)
    self.ctrl:onEvent(self.m_info.name)
end

return BlindBoxListViewCell
