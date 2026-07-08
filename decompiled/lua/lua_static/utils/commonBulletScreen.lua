-- @Author:fenghaibin 
-- @Date: 2020-11-18
-- @Description: 通用弹幕控件

local commonBulletScreen = class("commonBulletScreen", function()
    return cc.Layer:create()
end)

local TAG_TXT_BG = 1
local TAG_TXT = 2
local TAG_RWD_BG = 3

function commonBulletScreen:ctor(viewSize, commit_tbl, config)
    utils.getExtendClass( "Template_ui" ):create(self, "commonBulletScreen.ccbi", 0, viewSize, true, nil)
    self.m_viewSize = viewSize
    self.m_commitTxtTbl = commit_tbl
    self.config = {
        callback = nil,
        font_size = 18,
        show_cell_num = 5,
        show_bg = true,
        action_time = 3,
        cell_size = cc.size(0, 22),
        font_color = cc.c3b(255, 255, 255),
        common_bg = 'technology_11.png',
        special_tbl = {},
        special_color = cc.c3b(255, 255, 255),
        special_bg = 'technology_11.png',
        reward_txt_tbl = {},
        reward_color = cc.c3b(255, 255, 255),
        reward_interval = 10,
        reward_min_interval = nil,
        reward_max_interval = nil,
        reward_bg = 'technology_11.png',
        reward_bg_pos = cc.p(-90, -48),
    }
    if not table.isNilOrEmpty(config) then
        for k,v in pairs(config) do
            self.config[k] = v
        end
    end
	local touchLayer = cc.Layer:create()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer
    self:refreshNoticeList()
end

function commonBulletScreen:refresh(commit_tbl, config)
    self.m_commitTxtTbl = commit_tbl
    if not table.isNilOrEmpty(config) then
        for k,v in pairs(config) do
            self.config[k] = v
        end
    end
    self:refreshNoticeList()
end

function commonBulletScreen:refreshNoticeList()
    self.ui.m_commitNode:removeAllChildren()
    local commitTxtTbl = self.m_commitTxtTbl or {}
    local specialTxtTbl = self.config.special_tbl or {}
    if table.isNilOrEmpty(commitTxtTbl) then
		return
    end
    local showCellNum = self.config.show_cell_num
    local cellSize = self.config.cell_size
    local fontSize = self.config.font_size
    local rewardTbl = self.config.reward_txt_tbl
    local rewardInterval = self:getRewardInterval()
    local commonBgName = self.config.common_bg
    local specialFontColor = self.config.special_color
    local specialBgName = self.config.special_bg
    local rewardFontColor = self.config.reward_color
    local rewardBgName = self.config.reward_bg

    local viewSize = self.m_viewSize
    local oneCellHeight = math.floor(viewSize.height / showCellNum)
    local start_x = viewSize.width
    local node = cc.Node:create()
    local nodeTbl = {}
    for i = 1, showCellNum * 2 do
        local nodeTmp = cc.Node:create()
        local labelStr = commitTxtTbl[i]
        local n_label = cc.Label:createWithSystemFont(labelStr, "Helvetica", fontSize, cellSize)
        local fontColor = self.config.font_color
        local specialStr = table.find(specialTxtTbl, function(cur)
            return cur == labelStr
        end)
        local txtBgSprName = commonBgName
        if not string.isNilOrEmpty(specialStr) then
            fontColor = specialFontColor
            txtBgSprName = specialBgName
        end
        n_label:setColor(fontColor)
        n_label:setAnchorPoint(ccp(0, 0.5))
        n_label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        n_label:setTag(TAG_TXT)

        local rwdSpr = CCLoadSprite:createSprite(rewardBgName)
        rwdSpr:setAnchorPoint(ccp(0, 0))
        rwdSpr:setPosition(self.config.reward_bg_pos)
        rwdSpr:setTag(TAG_RWD_BG)

        rwdSpr:setVisible(false)

        local tmpW = n_label:getContentSize()
        local bgSpr = CCLoadSprite:createSprite(txtBgSprName)
        bgSpr:setSpriteWrapType(2)
        bgSpr:setWrappingRect(cc.rect(0, 0, tmpW.width + 60, cellSize.height))
        bgSpr:setAnchorPoint(ccp(0, 0.5))
        bgSpr:setPosition(cc.p(-30, 0))
        bgSpr:setTag(TAG_TXT_BG)

        nodeTmp:addChild(bgSpr)
        nodeTmp:addChild(rwdSpr)
        nodeTmp:addChild(n_label)

        if not self.config.show_bg then
            bgSpr:setVisible(false)
        end

        if not self.config.show_bg then
            bgSpr:setVisible(false)
        end

        local tblIdx = math.mod(i, showCellNum)
        tblIdx = tblIdx == 0 and showCellNum or tblIdx
        nodeTbl[tblIdx] = nodeTbl[tblIdx] or {}
        local po_y = viewSize.height - (tblIdx - 0.5) * oneCellHeight - 15
        nodeTmp:setPosition(cc.p(start_x, po_y))
        nodeTmp:setVisible(false)
        nodeTmp.nodeInnerCount = 0

        node:addChild(nodeTmp)
        table.insert(nodeTbl[tblIdx], nodeTmp)
    end
    self.m_oneCellHeight = oneCellHeight
    self.m_nodeTbl = nodeTbl
    local scrollView = cc.ScrollView:create()
	scrollView:setViewSize(viewSize)
	scrollView:addChild(node)
    self.ui.m_commitNode:addChild(scrollView)
    
    for i = 1, showCellNum do
        if commitTxtTbl[i] then
            self:spinNodes( nodeTbl[i][1] )
        end
    end
    local startShowIdx = showCellNum + 1
    local setRwdCount = 0
    local sequence = cc.Sequence:create(utils.getDelayAction( 0.1, function (  )
        setRwdCount = setRwdCount + 1
        for i = 1, showCellNum do
            local needRefreshIdx = true
            local find_node, idx = table.find(nodeTbl[i], function(cur)
                local pos_x = cur:getPositionX()
                local actionTime = self.config.action_time * 10
                if pos_x == start_x and cur.nodeInnerCount > actionTime then
                    return true
                end
                return false
            end)
            for _, v in ipairs(nodeTbl[i]) do
                if find_node then
                    v.nodeInnerCount = 0
                elseif v:getPositionX() == start_x then
                    v.nodeInnerCount = v.nodeInnerCount + 1
                end
                if find_node and v == find_node then
                    local nodeStr = commitTxtTbl[startShowIdx]
                    if not table.isNilOrEmpty(rewardTbl) 
                    and setRwdCount > rewardInterval * 10 then
                        setRwdCount = 0
                        nodeStr = rewardTbl[math.random(#rewardTbl)]
                        needRefreshIdx = false
                        rewardInterval = self:getRewardInterval()
                    end
                    if not string.isNilOrEmpty(nodeStr) then
                        local nodeLabel = v:getChildByTag(TAG_TXT)
                        local fontColor = self.config.font_color
                        local txtBgSprName = commonBgName
                        local specialStr = table.find(specialTxtTbl, function(cur)
                            return cur == nodeStr
                        end)
                        nodeLabel:setString(nodeStr)
                        local tmpW = nodeLabel:getContentSize()
                        local bgSpr = v:getChildByTag(TAG_TXT_BG)
                        bgSpr:setWrappingRect(cc.rect(0, 0, tmpW.width + 60, cellSize.height))
                        local rwdSpr = v:getChildByTag(TAG_RWD_BG)
                        if not string.isNilOrEmpty(specialStr) then
                            fontColor = specialFontColor
                            txtBgSprName = specialBgName
                        end
                        if table.findVar(rewardTbl, nodeStr) then
                            fontColor = rewardFontColor
                            -- txtBgSprName = rewardBgName
                            rwdSpr:setVisible(true)
                            bgSpr:setVisible(false)
                            v.is_reward_show = true
                        else
                            rwdSpr:setVisible(false)
                            bgSpr:setVisible(true)
                            v.is_reward_show = false
                        end
                        nodeLabel:setColor(fontColor)
                        if self.config.show_bg then
                            local spr = CCLoadSprite:call("loadResource", txtBgSprName)
                            if spr then
                                bgSpr:setSpriteFrame(spr)
                            end
                        end
                        self:spinNodes( v )
                    end
                    if needRefreshIdx then
                        if showCellNum > #commitTxtTbl then
                            startShowIdx = startShowIdx >= showCellNum and 1 or startShowIdx + 1
                        else
                            startShowIdx = startShowIdx >= #commitTxtTbl and 1 or startShowIdx + 1
                        end
                    end
                end
            end
        end
    end ))
    local action = cc.RepeatForever:create(sequence)
    node:runAction(action)
end

function commonBulletScreen:spinNodes( _node )
    _node:setVisible(true)
    local nodeLabel = _node:getChildByTag(TAG_TXT)
    local pos_y = _node:getPositionY()
    local start_x = self.m_viewSize.width
    local end_x = - nodeLabel:getContentSize().width
    local actionTime = self:getNodeActionTime(_node)
    local function callbackAfterMove()
        _node:setVisible(false)
        _node:setPositionX(start_x)
    end
    local moveto = cc.MoveTo:create(actionTime, cc.p(end_x, pos_y))
    local func = cc.CallFunc:create(callbackAfterMove)
    local sequence = cc.Sequence:create(moveto, func)
    _node:runAction(sequence)
end

function commonBulletScreen:getNodeActionTime(_node)
    local pos_y = _node:getPositionY()
    self.actionTimeTbl = self.actionTimeTbl or {}
    if not self.actionTimeTbl[pos_y] then
        local midNum = math.ceil(self.config.show_cell_num / 2)
        local baseL = math.random(0, midNum)
        local tmpTime = math.random(baseL * 10, (baseL + 1) * 10)
        local actionTime = self.config.action_time + tmpTime / 10
        self.actionTimeTbl[pos_y] = actionTime
    end
    return self.actionTimeTbl[pos_y]
end

function commonBulletScreen:onTouchBegan(x, y)
    return true
end

function commonBulletScreen:onTouchMoved(x, y)
    return true
end

function commonBulletScreen:onTouchEnded(x, y)
    if not self.config.callback then
        return
    end
    local nodeTbl = self.m_nodeTbl
    for k1,v1 in ipairs(nodeTbl) do
        for k2,v2 in ipairs(v1) do
            local pos = v2:convertToNodeSpace(cc.p(x, y))
            local nodeLabel = v2:getChildByTag(TAG_TXT)
            local rect = nodeLabel:getBoundingBox()
            if cc.rectContainsPoint(rect, ccp(pos.x, pos.y)) == true then
                local str = nodeLabel:getString()
                self.config.callback(str)
                return
            end
            if v2.is_reward_show then
                local rwdSpr = v2:getChildByTag(TAG_RWD_BG)
                local rectRwd = rwdSpr:getBoundingBox()
                if cc.rectContainsPoint(rectRwd, ccp(pos.x, pos.y)) == true then
                    local str = nodeLabel:getString()
                    self.config.callback(str)
                    return
                end
            end
        end
    end
end

function commonBulletScreen:getRewardInterval()
    if not self.config.reward_min_interval or not self.config.reward_max_interval then
        return self.config.reward_interval
    end
    return math.random(self.config.reward_min_interval, self.config.reward_max_interval)
end

return commonBulletScreen