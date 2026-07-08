local RechargeLegendCell = class("RechargeLegendCell", function()
    return cc.Layer:create()
end)

RechargeLegendCell.m_bgHeight = 130
local icon_size = 80

function RechargeLegendCell:create(idx)
    local ret = RechargeLegendCell.new()
    Drequire("game.RechargeLegend.RechargeLegendCell_ui"):create(ret)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret.ui.m_touchlayer:setTouchEnabled(true)
    ret.ui.m_touchlayer:registerScriptTouchHandler(onTouch)
    ret.ui.m_touchlayer:setSwallowsTouches(false)

    return ret
end

function RechargeLegendCell:refreshCell(info , idx)
    -- dump(info, "RechargeLegendCell:refreshCell+++",10)
    if not info.type then
        return
    end

    if tonumber(info.type) == 1 or tonumber(info.type) == 3 then
        self.ui.node_title:setVisible(true)
        self.ui.node_reward:setVisible(false)
        if tonumber(info.type) == 1 then
            self.ui.txt_title:setString(getLang("9200238") .. info.costPoint) -- 9200238=本联盟充值总金币：
        else
            self.ui.txt_title:setString(getLang("9200239") .. info.costPoint) -- 9200239=本联盟充值总人数：
        end
    elseif tonumber(info.type) == 2 or tonumber(info.type) == 4 then
        self.ui.node_title:setVisible(false)
        self.ui.node_reward:setVisible(true)
        self.touchFunc = info.touchFunc
        self.parent = info.parent
        self.ui.m_baseNode:removeAllChildren()
        if tonumber(info.type) == 2 then 
        	self.ui.m_btnTxt:setString(getLang("9200729", info.rewardMax)) -- 9200729=达到{0}金币
        else
            self.ui.m_btnTxt:setString(getLang("9200730", info.rewardMax)) -- 9200730=达到{0}人
        end

        -- 0 没达到
        -- 1 已领取
        -- 2 联盟达到了条件但是个人不能领取
        if info.state then
            if info.state == "1.5" then
                self.ui.txt_btn:setString(getLang("101313")) -- 101313=领取
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_tips:setVisible(false)
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(false)
            elseif info.state == "1" then
                self.ui.txt_tips:setString(getLang("9200713")) -- 9200713=已发放
                self.ui.btn_Charge:setVisible(false)
                self.ui.txt_btn:setVisible(false)
                self.ui.txt_tips:setVisible(true)
            elseif info.state == "2" then
                self.ui.txt_btn:setString(getLang("101313")) -- 101313=领取
                self.ui.txt_btn:setVisible(true)
                self.ui.txt_tips:setVisible(false)
                self.ui.btn_Charge:setVisible(true)
                self.ui.btn_Charge:setEnabled(true)
            end
        end
        self.reward = info.costReward
        self.cellNode = {}
    	for k,v in pairs(info.costReward) do
            if tonumber(v.type) == 5 then
                self:addLabel(v.type , nil , v.value, k)
            elseif tonumber(v.type) == 7 then
                self:addLabel(v.type , v.value.id, v.value.num, k)    
            end
        end
    end

end

function RechargeLegendCell:onEnter()
end

function RechargeLegendCell:onExit()
end

function RechargeLegendCell:onTouchBegan(x, y)
    -- dump(self.reward, "RechargeLegendCell onTouchBegan")
    self.touchItem = nil
    if touchInside(self.parent, x, y) then
        for k, reward in pairs(self.reward) do
            local baseNode = self.cellNode[k]
            if reward and tonumber(reward.type) == RewardTypeConfig.R_GOODS then
                if touchInside(baseNode, x, y) then
                    self.touch_x = x
                    self.touch_y = y
                    self.touchItem = reward
                    local newPos = self:convertToNodeSpace(cc.p(x, y))
                    self.touchFunc(true, self.touchItem, x, y)
                    return true
                end
            end
        end
    end
    return false
end

function RechargeLegendCell:onTouchMoved(x, y)
    -- dump("RechargeLegendCell onTouchBegan")
    if self.touchItem then
        if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
            self.touchFunc(false)
            self.touchItem = false
        end
    end
end
function RechargeLegendCell:onTouchEnded(x, y)
    -- dump("RechargeLegendCell onTouchBegan")
    if self.touchItem then
        self.touchFunc(false)
        self.touchItem = false
    end
end

function RechargeLegendCell:addLabel( itemType, id ,num, k)
    local halfHeight = icon_size*0.5
    local cellNode = cc.Node:create()
    cellNode:setAnchorPoint(cc.p(1, 1))
    cellNode:setContentSize(cc.size(icon_size, icon_size))
    local posx = 85 + 100*((k-1)%5)
    local posy = 5-(math.ceil(k/5)-1)*80
    cellNode:setPosition(posx, posy)

    self.ui.m_baseNode:addChild(cellNode)
    local iconBg = CCLoadSprite:call("createSprite","icon_kuang.png")
    iconBg:setScale(0.8)
    iconBg:setPosition(icon_size/2,icon_size/2)
    cellNode:addChild(iconBg)
    local iconNode = cc.Node:create()
    if tonumber(itemType) == 7 then
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(id), iconNode, CCSizeMake(icon_size, icon_size))
        iconNode:setPosition(iconBg:getPosition())
        cellNode:addChild(iconNode)
    elseif tonumber(itemType) == 5 then
        local goldSpr = CCLoadSprite:call("createSprite", "ui_gold.png")
        cellNode:addChild(goldSpr)
    end

    local itemName = CCCommonUtilsForLua:call("getNameById", tostring(id))
    if tonumber(itemType) == 5 then
        itemName = getLang("151412")
    end
    
    local label_bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    label_bg:setAnchorPoint(1,0)
    label_bg:setColor(cc.c3b(0,0,0))
    label_bg:setFlipX(true)
    label_bg:setPosition(icon_size,0)
    cellNode:addChild(label_bg)

    local label1 = cc.Label:createWithSystemFont("x"..tostring(num), "Helvetica", 18, cc.size(0,0))
    label1:setAnchorPoint(cc.p(1,0))
    label1:setPosition(icon_size,0)
    cellNode:addChild(label1)

    self.cellNode[k] = cellNode
end

function RechargeLegendCell:onClickChargeBtn(  )
    YesNoDialog:call("show", getLang("9200240")) -- 9200240=领取奖励需满足以下条件：\n\n-在活动期间有过付费行为\n从活动开始到结束都在本联盟，中途没有换盟/退盟
end

return RechargeLegendCell