local CrownDomainUnlockView = class("CrownDomainUnlockView", PopupBaseView)
local CrownManager = require("game.crown.CrownManager")
function CrownDomainUnlockView:create(params)
    local view = CrownDomainUnlockView.new()
    Drequire("game.crown.CrownDomainUnlockView_ui"):create(view)
    if view:initView(params) then
        return view
    end
end

function CrownDomainUnlockView:initView(params)
    self.dominionId = params.dominionId
    self.dominionCfgIndex = params.dominionIndex
    self:registerTouchFuncs()
    self.crownManager = require("game.crown.CrownManager")
    curDominionCfg = self.crownManager.dominionConfig[self.dominionId]
    self.curDominionCfg = curDominionCfg
    self.ui.m_nameLabel:setString(getLang(curDominionCfg.name))
    self.ui.m_domainDescLabel:setString(getLang(curDominionCfg.des))
    
    self:updateBottomInfo()
    self:updateView()
    return true
end

-- 属性内容
function CrownDomainUnlockView:updateView()
    self.ui.m_nodeTotalBuf:removeAllChildren()
    local tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffectMax(nil,nil,tonumber(self.dominionCfgIndex))
    if sizen(tblAllDesValues) > 0 then 
        tblAllDesValues = self.crownManager.sortTblAllDesValues(self.dominionCfgIndex, tblAllDesValues)
        local node = cc.Node:create()
        local curY = 0
        for k,v in pairs(tblAllDesValues) do 
            local msg1 = cc.Label:createWithSystemFont(getLang(v.desc), "Helvetica", 20, cc.size(0,0))
            msg1:setColor(cc.c3b(147, 147, 147))
            msg1:setAnchorPoint(cc.p(0, 0))
            msg1:setDimensions(400, 0)
            msg1:setPosition(ccp(10, curY))
            node:addChild(msg1)

            local tail = tblAllDesValueTails[v.desc] or ""
            local msg2 = cc.Label:createWithSystemFont(string.format("%.1f",v.value)..tail, "Helvetica", 20, cc.size(0,0))
            msg2:setColor(cc.c3b(135, 209, 99))
            msg2:setAnchorPoint(cc.p(1, 0))
            msg2:setDimensions(0, 0)
            msg2:setPosition(ccp(520, curY))
            node:addChild(msg2)
            curY = curY+msg1:getContentSize().height
        end
        node:setContentSize(cc.size(530, curY+10))
        node:setAnchorPoint(0.5, 1)

        local vHeight = self.ui.m_bufBg:getContentSize().height - 65
        local scrollView = cc.ScrollView:create()
        local viewSize = cc.size(530,vHeight)
        scrollView:setViewSize(viewSize)
        scrollView:setAnchorPoint(0.5,1)
        scrollView:setPosition(CCPoint(0,0))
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
end

function CrownDomainUnlockView:getEffectDesc(dominionId)
    local dominionIndex = CrownManager.dominionConfig[dominionId].index
    local crownResonanceOpen = CCCommonUtilsForLua:isFunOpenByKey("crown_resonance")
    local averageResonance = CrownManager.getAverageResonance()
    local tblAllDesValues = {} 
    local tblAllDesValueTails = {}
    for k, crown in pairs(CrownManager.crown_list) do
        local dCfg = CrownManager.getDominionDataByCrownId(crown.crownId)
        if dCfg.index == dominionIndex then
            local tblDes = string.split(crown.desc, "|")
            local tblValues = string.split(crown.value, "|")
            if #tblDes == #tblValues then 
                local tmpNewValues = {}
                for k,val in pairs(tblValues) do --去掉%
                    local q = string.find(val, "%%")
                    local parValue = 0
                    local strTail = ""
                    if q == string.len(val) then
                        local strValue = string.sub(val, 1,string.len(val)-1)
                        parValue = tonumber(strValue)
                        strTail = "%"
                    else
                        parValue = tonumber(val)
                    end
                    if crown.state == CrownManager.crownState_notActive then 
                        if crownResonanceOpen then
                            parValue = parValue * averageResonance / 100
                        else
                            parValue = parValue * tonumber(crown.assist_pre) / 10000
                        end
                    end
                    tmpNewValues[k] = parValue
                    tblAllDesValueTails[tblDes[k]]=strTail
                end

                for k,des in pairs(tblDes) do 
                    tblAllDesValues[des] = tmpNewValues[k]
                end
            end
        end
    end
    return tblAllDesValues,tblAllDesValueTails 
end

function CrownDomainUnlockView:onAddResBtnClick()
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.resId)
    PopupViewController:call("addPopupView", view)
end

-- 神域解锁
function CrownDomainUnlockView:onUnlockClick()
    -- Dprint('CrownDomainUnlockView:onUnlockClick....self.dominionId:', self.dominionId)
    self.crownManager.reqUnlockDominion(self.dominionId)
    self:onCloseButtonClick()
end 

function CrownDomainUnlockView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function CrownDomainUnlockView:onTouchMoved(x, y)
    self.touchedInView = false
end

function CrownDomainUnlockView:onTouchEnded(x, y)
    if self.touchedInView and (not touchInside(self.ui.m_sprBg, x, y)) then 
        self:onCloseButtonClick()
    end
end

function CrownDomainUnlockView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function CrownDomainUnlockView:sortTblAllDesValues(tblAllDesValues)
    local temp = { }
    for i,v in pairs(tblAllDesValues) do
        table.insert(temp,{desc= i, value=v})
    end
    
    table.sort(temp,function(a,b)
        return tonumber(a.desc) > tonumber(b.desc)
    end)
    return temp
end

function CrownDomainUnlockView:onEnter()
    registerScriptObserver(self, self.updateBottomInfo, MSG_TOOL_CHANGE)
end

function CrownDomainUnlockView:onExit()
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function CrownDomainUnlockView:updateBottomInfo()
    local unlockEnable = false
    local activation = self.curDominionCfg.activation
    self.ui.m_presNode:setVisible(not string.isNilOrEmpty(activation))
    if not string.isNilOrEmpty(activation) then
        local activationList = string.splitNSep(activation, ";")
        local resId = activationList[1]
        self.resId = resId
        local costNum = activationList[2]
        local resCount = ToolController:call("getToolInfoByIdForLua", tonumber(resId)):call("getCNT") or 0
        unlockEnable = resCount >= tonumber(costNum)
        local picName = CCCommonUtilsForLua:getPropByIdGroup("goods",resId, "icon") .. ".png"
        local frame = CCLoadSprite:call("createSprite", picName)
        CCCommonUtilsForLua:call("setSpriteMaxSize", frame, 40, true)
        self.ui.m_ResNode:removeAllChildren()
        self.ui.m_ResNode:addChild(frame)

        local color = resCount > 0 and 'ffffffff' or 'f3000fff'
        local content = table.concat({'<s 18><c', color, '>' ,resCount, '<s 18><c ffffffff>', "/", '<s 18><c ffffffff>',costNum}, '')
        richText = IFHyperlinkText:call("create", content, cc.size(400,0), true)
        richText:setAnchorPoint(ccp(0.5, 0.5))
        richText:setPosition(self.ui.m_lbCostDesc:getPosition())
        self.ui.m_lbCostDesc:removeAllChildren()
        self.ui.m_lbCostDesc:addChild(richText)
        local str = resCount .. "/" .. costNum
        
        self.ui.m_ResLabel:setString(str)
        local lbResWidth = self.ui.m_ResLabel:getContentSize().width
        local orgResBgSize = self.ui.m_pReslbBg:getContentSize()
        if lbResWidth + 50 > orgResBgSize.width then
            local nWidth = lbResWidth + 50 + 20
            self.ui.m_pReslbBg:setContentSize(nWidth, orgResBgSize.height)
            self.ui.m_ResNode:setPositionX(-nWidth*0.5)
            self.ui.m_PlusNode:setPositionX(nWidth*0.5) 
        end
    end
    self.ui.m_unlockBtn:setEnabled(unlockEnable)
end

return CrownDomainUnlockView