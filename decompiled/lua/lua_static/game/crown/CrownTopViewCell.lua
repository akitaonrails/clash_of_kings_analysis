
local CrownTopViewCell = class("CrownTopViewCell",
    function()
        return cc.Layer:create()
    end
)
CrownTopViewCell.__index = CrownTopViewCell
local CrownSmallCell = Drequire("game.crown.CrownSmallCell")

function CrownTopViewCell:create(info,parentNode)
    local ret = CrownTopViewCell.new()
    local parentSize = parentNode:getContentSize()
    if parentSize.height < 920 then
        parentSize.height = 920
    end
    Drequire("game.crown.CrownTopViewCell_ui"):create(ret, 0, parentSize)
    ret:initView(info,parentNode)
    return ret
end


function CrownTopViewCell:initView(info,parentNode)
    -- dump(info,"CrownTopViewCell:initView+++")
    local picName = "crownNewBg.png"
    local spr = nil
    local icon = CCLoadSprite:call("getSF", picName)
    if icon then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5, 1)
        spr:setPositionY(70)
        self.ui.m_nodeBg:addChild(spr)
    else
        dump(picName, "error+++:bg icon is not found")
    end

    LuaScriptGuideController:getInstance():addUI("ArtifactMain_INF_1", self.ui.m_btnCrown4)

    self.ui.m_propLabel:setString(getLang("5600225"))
    -- self.ui.m_propLabelL:setString(getLang("5600225"))
    -- self.ui.m_propLabelR:setString(getLang("5600231"))
    self.crownManager = require("game.crown.CrownManager")
    local function touchHandle( eventType, x, y )   
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:initParticles()

    self.m_isFreyrShipOpen = CCCommonUtilsForLua:isFunOpenByKey("FreyrShipOpen")
    self.ui.m_crownNode4:setVisible(self.m_isFreyrShipOpen)
    if self.m_isFreyrShipOpen then
        self.ui.m_crownNode2:setPosition(cc.p(-225, -260))
        self.ui.m_crownNode3:setPosition(cc.p(225, -260))
    else
        self.ui.m_crownNode2:setPosition(cc.p(-180, -150))
        self.ui.m_crownNode3:setPosition(cc.p(180, -150))
    end

    self.ui.m_resonateBtn:setVisible(CCCommonUtilsForLua:isFunOpenByKey("crown_resonance"))
end

function CrownTopViewCell:initParticles( )
    --粒子效果
    local tblParticle = {
            {"m_nodeBgPar1","shenqi_3",0,0,1},
            {"m_nodeBgPar1","shenqi_4",-20,0,2},
            {"m_nodeBgPar1","shenqi_5",0,0,1}
        }
    self.ui["m_nodeBgPar1"]:removeAllChildren()
    
    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticle", parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)
            particle:setContentSize(99999,99999)
            particle:setPosition(parInfo[3],parInfo[4])
            particle:setScale(parInfo[5])
        end
    end
end

function CrownTopViewCell:updateView()
    if self.tblRestoreInfo then 
        self:doBackViewAni() 
    end
    local sourceData = self.crownManager.getCrownSamllCellData(2)
    self.sourceData = sourceData
    dump(sourceData, "CrownTopViewCell:updateView+++",10)
    local tblNewPositions = {}
    local crownCount = #sourceData
    if crownCount == 2 and not self.tblRestoreInfo then 
        tblNewPositions[1]={x=-180, y=-280} 
        tblNewPositions[2]={x=180, y=-280}
    end

    for k,info in pairs(sourceData) do 
        local smallCell = CrownSmallCell:create()
        smallCell:refreshCell(info)
        local node = self.ui["m_crownNode"..info.index]
        local btn = self.ui["m_btnCrown"..info.index]
        local picNode = self.ui["m_nodePic"..info.index]
        if node then 
            if k == 4 and not self.m_isFreyrShipOpen then
                node:setVisible(false)
            else
                node:setVisible(true)
            end
            picNode:removeAllChildren()
            smallCell:ignoreAnchorPointForPosition(false)
            smallCell:setAnchorPoint(0.5, 0.5)
            picNode:addChild(smallCell)

            if info.index == 5 then 
                LuaScriptGuideController:getInstance():addUI("ArtifactMain_INF_2", node)
            end

            if info.orgState == self.crownManager.crownState_notHave then
                local baseData = CCCommonUtilsForLua:getPropDictByIdGroup("imperial_crown_base", info.crownId)
                if baseData.unlok_desc and baseData.unlok_desc ~= "" then
                    self.ui["m_btnCrownLabel"..info.index]:setString(getLang(baseData.unlok_desc, baseData.unlok_value))
                else
                    self.ui["m_btnCrownLabel"..info.index]:setString(info.crowState)
                end
            else
                self.ui["m_btnCrownLabel"..info.index]:setString(info.crowState)
            end
            if tblNewPositions[k] then 
                node:setPosition(tblNewPositions[k].x, tblNewPositions[k].y)
            end
        end
        local btnImg = (info.orgState ~= self.crownManager.crownState_notHave) and "BTN_lvanniu.png" or "BTN_huanganniu.png"
        CCCommonUtilsForLua:call("setButtonSprite", btn, btnImg) 
    end

    local maxCrownCount = 5
    for k=#sourceData+1, maxCrownCount do 
        local node = self.ui["m_crownNode"..k]
        if node then 
            node:setVisible(false)
        end
    end

    self.ui.m_nodeTotalBuf:removeAllChildren()
    local tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffect()
    if sizen(tblAllDesValues) > 0 then 
        local node = cc.Node:create()
        local curY = 0
        for des,val in pairs(tblAllDesValues) do 
            local msg1 = cc.Label:createWithSystemFont(getLang(des), "Helvetica", 20, cc.size(0,0))
            msg1:setColor(cc.c3b(147, 147, 147))
            msg1:setAnchorPoint(cc.p(0, 0))
            msg1:setDimensions(400, 0)
            msg1:setPosition(ccp(0, curY))
            node:addChild(msg1)

            local tail = tblAllDesValueTails[des] or ""
            local msg2 = cc.Label:createWithSystemFont(string.format("%.1f",val)..tail, "Helvetica", 20, cc.size(0,0))
            msg2:setColor(cc.c3b(124, 187, 148))
            msg2:setAnchorPoint(cc.p(1, 0))
            msg2:setDimensions(0, 0)
            msg2:setPosition(ccp(520, curY))
            node:addChild(msg2)
            curY = curY+msg1:getContentSize().height
        end
        node:setContentSize(cc.size(600, curY+10))
        node:setAnchorPoint(0.5, 1)
        if curY >= 50 then 
            local size = self:getContentSize()
            size.height = size.height+(curY+200)
            self:setContentSize(size)
        end

        local scrollView = cc.ScrollView:create()
        local viewSize = self.ui.m_pScale9SpriteBg:getContentSize()
        viewSize.height = viewSize.height - 90
        scrollView:setViewSize(viewSize)
        scrollView:setAnchorPoint(0.5,1)
        scrollView:setPosition(CCPoint(50,-35))
        scrollView:ignoreAnchorPointForPosition(false)
        scrollView:setDirection(1)
        scrollView:setClippingToBounds(true)
        scrollView:setBounceable(true)
        scrollView:addChild(node)
        self.ui.m_nodeTotalBuf:addChild(scrollView)
        local contentSize = node:getContentSize()
        scrollView:setContentSize(contentSize)
        scrollView:setContentOffset(CCPoint(0, viewSize.height - contentSize.height))
        if viewSize.height > contentSize.height then
            scrollView:setTouchEnabled(false)
        end
        self.ui.m_nodeTotalBuf:addChild(scrollView)
    end
    self.tblRestoreInfo = nil
end

function CrownTopViewCell:onTouchBegan(x, y)
    self.touchMoved = true
    if self.boxSpr and touchInside(self.boxSpr, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end
    return false
end

function CrownTopViewCell:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchMoved = true
    end
end

function CrownTopViewCell:onTouchEnded(x, y)
    if not self.touchMoved and self.boxSpr and touchInside(self.boxSpr, x, y) then
        
    end
end

function CrownTopViewCell:onEnter()
    self:updateView()
    registerScriptObserver(self, self.updateView, "crown.active") 
    registerScriptObserver(self, self.onDoNextViewAni, "MSG_CrownNew2doNextViewAni") 
    registerScriptObserver(self, self.updateView, self.crownManager.msg_unlockCrownCommand) 
    registerScriptObserver(self, self.updateView, "CrownResonateView:refreshView") 

end

function CrownTopViewCell:onExit()
    unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, "MSG_CrownNew2doNextViewAni")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    unregisterScriptObserver(self, "CrownResonateView:refreshView") 
end

function CrownTopViewCell:doBackViewAni()
    dump("CrownTopViewCell:doBackViewAni+++")
    local move1 = cc.MoveTo:create(0.5, self.tblRestoreInfo.nodeCircleFromPos)
    local scaleTo1 = cc.ScaleTo:create(0.5, 1, 1)
    local spawn = cc.Spawn:create(move1,scaleTo1)
    local function callback( ... )
        self.ui.m_nodeBgPar1:setVisible(true)
    end 
    local seq = cc.Sequence:create(spawn, cc.CallFunc:create(callback))
    self.ui.m_nodeBgCircle:runAction(seq)

    for k=1, 5 do 
        local node = self.ui["m_crownNode"..k]
        local btn = self.ui["m_btnCrown"..k]
        local picNode = self.ui["m_nodePic"..k]
        if node then 
            if node == self.tblRestoreInfo.crownNode then 
                node:stopAllActions()
                local move1 = cc.MoveTo:create(0.5, self.tblRestoreInfo.crownFromPos)
                node:runAction(move1)
            else
                fadeInAllNodes(node, 1.0)
            end
        end
    end
    fadeInAllNodes(self.ui.m_nodeBottomMain, 0.5)
    fadeInAllNodes(self.ui.m_pScale9SpriteBg, 0.5)
end

function CrownTopViewCell:doNextViewAni(indexBtn)
    dump(indexBtn, "CrownTopViewCell:doNextViewAni+++")
    self.tblRestoreInfo = {}
    self.tblRestoreInfo.nodeCircleFromPos = cc.p(self.ui.m_nodeBgCircle:getPositionX(),self.ui.m_nodeBgCircle:getPositionY())
    local toPosx = self.ui.m_nodeCirclePos2:getPositionX()
    local toPosy = self.ui.m_nodeCirclePos2:getPositionY()
    local toPos = cc.p(toPosx, toPosy)
    local move1 = cc.MoveTo:create(0.5, toPos)
    local scaleTo1 = cc.ScaleTo:create(0.5, 0.5, 0.5)
    local spawn = cc.Spawn:create(move1,scaleTo1)

    local function callback( ... )
        self.crownManager.isFirstTimeOpenCrownMainView = true
        local view = Drequire("game.crown.CrownMainViewEx"):create(indexBtn)
        PopupViewController:addPopupInView(view)
    end 
    local seq = cc.Sequence:create(spawn, cc.CallFunc:create(callback))
    self.ui.m_nodeBgCircle:runAction(seq)
    self.ui.m_nodeBgPar1:setVisible(false)

    for k=1, 5 do 
        local node = self.ui["m_crownNode"..k]
        local btn = self.ui["m_btnCrown"..k]
        local picNode = self.ui["m_nodePic"..k]
        if node then 
            if k == indexBtn then 
                local move1 = cc.MoveTo:create(0.5, toPos)
                self.tblRestoreInfo.crownFromPos = ccp(node:getPositionX(), node:getPositionY())
                node:runAction(move1)
                self.tblRestoreInfo.crownNode = node
            else
                fadeOutAllNodes(node, 0)
                node:setVisible(false)
            end
        end
    end
    fadeOutAllNodes(self.ui.m_nodeBottomMain, 0.5)
    fadeOutAllNodes(self.ui.m_pScale9SpriteBg, 0.5)
end

function CrownTopViewCell:onDoNextViewAni(dict)
    if dict then 
        local data = dictToLuaTable(dict)
        if data.crownIndex then 
            self:doNextViewAni(data.crownIndex)
        end
    end
end

function CrownTopViewCell:doBtnClick(index)
    for k, crown in pairs(self.sourceData) do 
        if crown.index == index then 
            if crown.orgState == self.crownManager.crownState_notActive then 
                local params = {}
                params.crownId = crown.crownId
                local view = Drequire("game.crown.CrownActiveAckView"):create(params)
                if view then
                    PopupViewController:addPopupView(view)
                end
            elseif crown.orgState == self.crownManager.crownState_notHave then 
                -- dump("CrownTopViewCell:CrownUnlockView+++")
                if not isFunOpenByKey("FreyrShip_new") and index == 4 then -- 弗雷的神船
                    local view = Drequire("game.WelfareIntegrate.WelfareIntegrateMainView"):create({firstViewKey = "FreyrShip"})
                    PopupViewController:addPopupInView(view)
                else
                    local view = Drequire("game.crown.CrownUnlockView"):create(crown)
                    self.crownManager.unlockFrom=1
                    PopupViewController:addPopupView(view)
                end
            else
                self:doNextViewAni(index)
            end
            break
        end
    end
end 

function CrownTopViewCell:onCrown1BtnClicked()
    self:doBtnClick(1)
end

function CrownTopViewCell:onCrown2BtnClicked()
    self:doBtnClick(2)
end

function CrownTopViewCell:onCrown3BtnClicked()
    self:doBtnClick(3)
end

function CrownTopViewCell:onCrown4BtnClicked()
    self:doBtnClick(4)
end

function CrownTopViewCell:onClickResonateBtn()
    local view = Drequire("game.crown.CrownResonateView"):create()
    PopupViewController:addPopupView(view)
end

return CrownTopViewCell

