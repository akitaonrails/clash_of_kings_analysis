--[[
    英雄多卡池招募：预览单元格
	2021.5.11	Awen
]]

local HeroRecruitPreviewCell = class("HeroRecruitPreviewCell", function() return cc.Layer:create() end )
local HeroManager = require("game.hero.HeroManager")

function HeroRecruitPreviewCell:create()
    local ret = HeroRecruitPreviewCell.new()
    Drequire("game.hero.recruit.HeroRecruitPreviewCell_ui"):create(ret)
    ret:initCell()
    return ret
end

function HeroRecruitPreviewCell:initCell()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function HeroRecruitPreviewCell:refreshCell(info, idx)
    self.data = info
    if info.type == 0 then  --分割线
        self.ui.m_nodeLine:setVisible(true)
        self.ui.m_nodeCell:setVisible(false)
        self.ui.m_labelTitle:setString(_lang(info.title))
    else
        self.ui.m_nodeLine:setVisible(false)
        self.ui.m_nodeCell:setVisible(true)
        self.m_bg = {}
        for index = 1, 3 do
            if index <= #info.data then
                self.ui['m_nodeCell' .. index]:setVisible(true)
                self.ui['m_nodeAct' .. index]:setVisible(false)
                
                local nodeIcon = self.ui['m_nodeIcon' .. index]
                nodeIcon:removeAllChildren()
                local itemId = info.data[index].itemId
                if info.data[index].type == "2" then --道具
                    local itemColor = CCCommonUtilsForLua:getPropById(itemId, "color")
                    local colorName = 'bai'
				    local color = math.min(math.max(atoi(itemColor) , 0) , 5)
				    -- 因为英雄的背景道具背景规则不一致，需要重新匹配，背景以英雄为准
				    -- 英雄：012345，白橙绿蓝紫金
				    -- 道具：012345，白绿蓝紫橙金
				    if color == 1 then colorName = 'lv'
				    elseif color == 2 then colorName = 'lan'
				    elseif color == 3 then colorName = 'zi'
				    elseif color == 4 then colorName = 'cheng'
				    elseif color == 5 then colorName = 'huang'
				    end
                    colorName = string.format("BG_yingxiongpinzhikuang_%s.png", colorName)
                    local colorBg = CCLoadSprite:createSprite(colorName)
                    colorBg:setScale(1.5)
                    nodeIcon:addChild(colorBg)

				    -- 添加图标
				    local pic = CCCommonUtilsForLua:call("getIcon", itemId)
				    if string.isNilOrEmpty(pic) == false then
				        local spr = CCLoadSprite:createSprite(pic)
				        nodeIcon:addChild(spr)
				    end
				    -- 设置名称
                    local rate = tonumber( info.data[index].rate) * 100 / tonumber( info.data[index].maxRate)
                    rate = math.max(0.0001,rate)
                    local formatted_num = string.format("%.4f%s",rate,"%")
                   
                    self.ui['m_labelRate' .. index]:setString(formatted_num)
                    self.ui['m_labelName' .. index]:setString(CCCommonUtilsForLua:call("getNameById", itemId))
                elseif info.data[index].type == "1" then --英雄
                    local color = atoi(CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", itemId, "type"))
                    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "general_base", itemId, "name")
                    local colorName = 'bai'
                    if color == 1 then colorName = 'cheng'
                    elseif color == 2 then colorName = 'lv'
                    elseif color == 3 then colorName = 'lan'
                    elseif color == 4 then colorName = 'zi'
                    elseif color == 5 then colorName = 'huang'
                    end
                    colorName = string.format("BG_yingxiongpinzhikuang_%s.png", colorName)
                    local colorBg = CCLoadSprite:createSprite(colorName)
                    colorBg:setScale(1.5)
                    nodeIcon:addChild(colorBg)
                    table.insert(self.m_bg, colorBg)

                    local head = HeroManager.createHeroHead(itemId)
                    if head then
                        head:setScale(0.7)
                        head:setAnchorPoint(cc.p(0.5, 0.5))
                        nodeIcon:addChild(head)
                    end
                    -- 设置名称
                    self.ui['m_labelName' .. index]:setString(getLang(name))

                    local rate = tonumber( info.data[index].rate) * 100 / tonumber( info.data[index].maxRate)
                    rate = math.max(0.0001,rate)
                    local formatted_num = string.format("%.4f%s",rate,"%")
                    self.ui['m_labelRate' .. index]:setString(formatted_num)
                end

            else
                self.ui['m_nodeCell' .. index]:setVisible(false)
            end
        end
    end
end

function HeroRecruitPreviewCell:onTouchBegan(x, y)
    if self.data and self.data.type == 1 then
        for index = 1, 3 do
            if self.m_bg[index] and isTouchInsideVis(self.m_bg[index], x, y) then
                self.touchx = x
                self.touchy = y
                self.touchMoved = false
                self.touchIndex = index
                return true
            end
        end
    end
    return false
end

function HeroRecruitPreviewCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function HeroRecruitPreviewCell:onTouchEnded(x, y)
    if self.touchMoved then
        return 
    end

    local data = self.data.data[self.touchIndex]
    if data == nil then 
		return 
	end
	local heroId = data.itemId
    CCSafeNotificationCenter:postNotification("HeroRecruitPreviewDialog:onCloseBtnClick")
    local view = Drequire('game.hero.NewUI_v2.HeroMainView'):create(heroId, { [1]  =  heroId }, true)
    PopupViewController:addPopupInView(view)
end
return HeroRecruitPreviewCell
