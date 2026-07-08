-- --@author: mm
-- --@date: 2016-12-07
-- --@desc:卧槽这个类似乎是被废弃的？真是尴尬，先全部注释了。

-- --pre decl
-- local print = print
-- local math = math
-- local loprint = function(...)
--     print(...)
-- end

-- local cc = cc
-- local _lang = _lang
-- local _lang_1 = _lang_1
-- local _lang_2 = _lang_2
-- local CCLoadSprite = CCLoadSprite
-- local isTouchInside = isTouchInside

-- --class
-- local AllRankListCell = class("AllRankListCell",
--     function()
--         return cc.Layer:create()
--     end
-- )

-- --fields
-- AllRankListCell.m_nameLabel = nil --SF LabelIF
-- AllRankListCell.m_moreBtn = nil --SF ControlButton
-- AllRankListCell.m_headNode = nil --SF Node
-- AllRankListCell.m_listNode = nil
-- AllRankListCell.m_nodeContent = nil
-- AllRankListCell.m_top1 = nil
-- AllRankListCell.m_top2 = nil
-- AllRankListCell.m_bgContainer = nil
-- AllRankListCell.m_bg1 = nil --SF S9Sprite
-- AllRankListCell.m_bg2 = nil
-- AllRankListCell.m_scrollView = nil --SF ScrollView
-- AllRankListCell.m_startPoint = cc.p(0, 0) --Point
-- AllRankListCell.m_parentType = 0 --int

-- --functions
-- function AllRankListCell:create(parentType) -- AllRankListCell-int
--     local view = AllRankListCell.new()
--     if view:initView(parentType) == false then
--         return nil
--     end
--     return view
-- end

-- function AllRankListCell:initView(parentType)
--     if not parentType then
--         return false
--     end

--     self.m_parentType = parentType

--     local proxy = cc.CCBProxy:create()
--     local ccbiURL = "ccbi/AllRankListCell_Lua.ccbi"
--     local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
--     if nodeccb == nil then
--         print("ResInfoCell loadccb error")
--         return false
--     else
--         loprint("ResInfoCell loadccb done")
--     end

--     self.ccbNode = nodeccb
--     self:addChild(nodeccb)

--     -- //当前联盟排行2条,玩家排行4条..为了展示全,所以暂定玩家高度4,联盟2
--     local nodeSize = self.m_listNode:getContentSize()
--     local cellH = 70
--     local cellTotalH = 0
--     if(self.m_parentType==1) then
--         cellTotalH = cellH * 4
--     elseif(self.m_parentType==2) then
--         cellTotalH = cellH * 2
--     elseif(self.m_parentType == 3) then
--         local h = cc.Director:sharedDirector():getIFWinSize().height
--         local totalH = h - 80
--         if (totalH >= 900) then
--             cellTotalH = cellH * 6
--         else
--             cellTotalH = cellH * 5
--         end
--     end

--     local changeH = nodeSize.height - cellTotalH
--     self.m_listNode:setContentSize(cc.size(nodeSize.width, cellTotalH))
    
--     self.m_top1:setPositionY(self.m_top1:getPositionY() - changeH)
--     self.m_top2:setPositionY(self.m_top2:getPositionY() - changeH)
--     self.m_bg1:setContentSize(self.m_bg1:getContentSize() + cc.size(0, -changeH))
--     self.m_bg2:setContentSize(self.m_bg2:getContentSize() + cc.size(0, -changeH))
    
--     local totalAddH = -changeH
--     local num = 0
--     while (totalAddH > 0) do
--         local sprite = CCLoadSprite:createSprite("Ranking_tiaomu_bg9.png")
--         sprite:setAnchorPoint(cc.p(0.5, 0))
--         sprite:setPositionY(num * sprite:getContentSize().height)
--         totalAddH = totalAddH - sprite:getContentSize().height
--         self.m_bgContainer:addChild(sprite)
--         num = num + 1
--     end
    
--     self.m_scrollView = cc.ScrollView:create(self.m_listNode:getContentSize())
--     self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
--     self.m_scrollView:setTouchPriority(TouchPriority.Touch_Default)
--     self.m_listNode:addChild(self.m_scrollView)
    
--     local name = ""
--     local pic = ""
--     local curY = 0
--     local count = 0

--     local arlscPath = "game.city.AllRankListSmallCell"
--     package.loaded[arlscPath] = nil
--     local AllRankListSmallCell = require(arlscPath)

--     if (self.m_parentType == 1 or self.m_parentType == 3) then --//个人排行榜
--         local cell3 = AllRankListSmallCell:create(4)
--         cell3:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell3)
--         curY = curY + cellH
--         count= count + 1
        
--         name = _lang("108101") .. " " .. _lang("108100")
--         pic = "Ranking_icon.png"
--         local cell2 = AllRankListSmallCell:create(3)
--         cell2:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell2)
--         curY = curY + cellH
--         count = count + 1
--         local cell1 = AllRankListSmallCell:create(2)
--         cell1:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell1)
--         curY = curY + cellH
--         count = count + 1
--         local cell = AllRankListSmallCell:create(1)
--         cell:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell)
--         curY  = curY + cellH
--         count = count + 1
--     end

--     if(self.m_parentType==2 or self.m_parentType == 3)then
--         local cell1 = AllRankListSmallCell:create(21)
--         cell1:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell1)
--         curY = curY + cellH
--         count = count + 1
--         name = _lang("108102") .. " " .. _lang("108100")
--         pic = "Allance_flay.png"
--         local cell = AllRankListSmallCell:create(20)
--         cell:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell)
--         curY = curY + cellH
--         count = count + 1
--     end

--     if ((self.m_parentType==1 or self.m_parentType == 3) and CCCommonUtils:isFunOpenByKey("wr_switch")) then
--         local cell = AllRankListSmallCell:create(5)
--         cell:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell)
--         curY = curY + cellH
--         count = count + 1
        
--         local cell1 = AllRankListSmallCell:create(6)
--         cell1:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell1)
--         curY = curY + cellH
--         count = count + 1
--     end
    
--     if (self.m_parentType == 1 or self.m_parentType == 3) then --// and CCCommonUtils:isFunOpenByKey("send_flower")
--         local cell = AllRankListSmallCell:create(7)
--         cell:setPosition(cc.p(0, curY))
--         self.m_scrollView:addChild(cell)
--         curY = curY + cellH
--         count = count + 1
--     end
    
--     if(self.m_parentType == 3) then
--         pic = "Ranking_icon.png"
--         name = _lang("108100")
--     end

--     if (count > 3) then
--         self.m_moreBtn:setVisible(true)
--     else
--         self.m_moreBtn:setVisible(true)
--     end
--     self.m_nameLabel:setString(name)
--     local picspr = CCLoadSprite:createSprite(pic)
--     picspr:setScale(100.0 / picspr:getContentSize().height)
-- -- //    if(self.m_parentType==2){
-- -- //        picspr:setScale(0.8)
-- -- //    }elseif(self.m_parentType==1){
-- -- //        picspr:setPositionY(14)
-- -- //    }

--     self.m_headNode:addChild(picspr)
--     self.m_scrollView:setContentSize(cc.size(nodeSize.width,curY))
--     self.m_scrollView:setContentOffset(cc.p(0, cellTotalH - curY))

--     registerNodeEventHandler(self)

--     return true
-- end

-- function AllRankListCell:onEnter()
--     if (self.m_scrollView) then
--         self.m_scrollView:setTouchEnabled(true)
--     end
--     -- CCNode:onEnter()
-- end

-- function AllRankListCell:onExit()
--     if (self.m_scrollView) then
--         self.m_scrollView:setTouchEnabled(false)
--     end
--     -- CCNode:onExit()
-- end

-- function AllRankListCell:onMoreBtnClick(pSender, pCCControlEvent)
--     local pos = self.m_scrollView:getContentOffset()
--     local minPos = self.m_scrollView:minContainerOffset()
--     local maxPos = self.m_scrollView:maxContainerOffset()
--     pos.y = pos.y + 70
--     if (pos.y > maxPos.y) then
--         pos.y = maxPos.y
--     end

--     if (pos.y < minPos.y) then
--         pos.y = minPos.y
--     end

--     self.m_scrollView:setContentOffset(pos,0.5)
-- end

-- return AllRankListCell
