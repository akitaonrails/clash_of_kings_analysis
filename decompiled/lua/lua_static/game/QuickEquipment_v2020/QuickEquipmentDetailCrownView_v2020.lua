--[[
    QuickEquipmentDetailCrownView_v2020
    一键换装 - 神器
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailCrownView_v2020 = class("QuickEquipmentDetailCrownView_v2020", cc.Layer)
local QuickEquipmentDetailCrownCell_v2020 = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownCell_v2020")

function QuickEquipmentDetailCrownView_v2020:create(params)
    local ret = QuickEquipmentDetailCrownView_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownView_v2020_ui"):create(ret, 0, cc.size(params.viewSize.width, params.viewSize.height-40))
    if ret:initView(params) then
        return ret
    end
end

function QuickEquipmentDetailCrownView_v2020:initView(params)
    self.saveBtn = params.saveBtn
    self:setPositionY(params.viewSize.height-40)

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

    self.ui.m_propLabel:setString(getLang("5600225"))
    self.ui.m_propLabelL:setString(getLang("5600225"))
    self.ui.m_propLabelR:setString(getLang("5600231"))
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

    self.m_settingCrown = QuickEquipmentController_v2020.getInstance():getSettingCrownId()
    self.m_selectCrown = self.m_settingCrown
    return true
end

function QuickEquipmentDetailCrownView_v2020:initParticles( )
    --粒子效果
    local tblParticle = {
            {"m_nodeBgPar1","shenqi_3",0,0},
            {"m_nodeBgPar1","shenqi_4",0,0},
            {"m_nodeBgPar1","shenqi_5",0,0}
        }
    self.ui["m_nodeBgPar1"]:removeAllChildren()
    
    for _,parInfo in pairs(tblParticle) do 
        local particle = ParticleController:call("createParticle", parInfo[2])
        if particle then
            self.ui[parInfo[1]]:addChild(particle)
            particle:setContentSize(99999,99999)
            particle:setPosition(parInfo[3],parInfo[4])
        end
    end
end

function QuickEquipmentDetailCrownView_v2020:onShow()
    self.saveBtn:setEnabled(false)
end

function QuickEquipmentDetailCrownView_v2020:checkChanged()
    if self.m_selectCrown == self.m_settingCrown then
        return false
    end
    return true
end

function QuickEquipmentDetailCrownView_v2020:refreshView()
    self.m_settingCrown = QuickEquipmentController_v2020.getInstance():getSettingCrownId()
    self.m_selectCrown = self.m_settingCrown
    self:updateView()
    self.saveBtn:setEnabled(self:checkChanged())
end

function QuickEquipmentDetailCrownView_v2020:reset()
    self:refreshView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailCrownView_v2020:saveData()
    if self:checkChanged() then
        QuickEquipmentController_v2020.getInstance():saveCrownData(self.m_selectCrown)
        self.saveBtn:setEnabled(false)
    end
end


function QuickEquipmentDetailCrownView_v2020:updateView()
    if self.tblRestoreInfo then 
        self:doBackViewAni() 
    end

    self.sourceData = self.crownManager.getCrownSamllCellData(2)
    local tblNewPositions = {}
    local crownCount = #self.sourceData
    if crownCount == 2 and not self.tblRestoreInfo then 
        tblNewPositions[1]={x=-180, y=-280} 
        tblNewPositions[2]={x=180, y=-280}
    end

    for k,info in pairs(self.sourceData) do 
        local node = self.ui["m_crownNode"..info.index]
        local btn = self.ui["m_btnCrown"..info.index]
        local picNode = self.ui["m_nodePic"..info.index]
        if node then 
            node:setVisible(true)
            local smallCell = picNode:getChildByTag(10000)
            if not smallCell then
                smallCell = QuickEquipmentDetailCrownCell_v2020:create(function(toBeActivedCrownId)
                    self:refreshProperty(toBeActivedCrownId)
                end)

                smallCell:ignoreAnchorPointForPosition(false)
                smallCell:setAnchorPoint(0.5, 0.5)
                smallCell:setTag(10000)
                picNode:addChild(smallCell)
            end

            smallCell:refreshCell(info, self.m_selectCrown)
            local str = info.crownId == self.m_selectCrown and "5600221" or "5600222"
            self.ui["m_btnCrownLabel"..info.index]:setString(getLang(str))
            if tblNewPositions[k] then 
                node:setPosition(tblNewPositions[k].x, tblNewPositions[k].y)
            end
        end
        local btnImg = (info.orgState ~= self.crownManager.crownState_notHave) and "BTN_lvanniu.png" or "BTN_huanganniu.png"
        CCCommonUtilsForLua:call("setButtonSprite", btn, btnImg) 
        btn:setEnabled(info.orgState ~= self.crownManager.crownState_notHave)
    end

    local maxCrownCount = 5
    for k = #self.sourceData+1, maxCrownCount do 
        local node = self.ui["m_crownNode"..k]
        if node then 
            node:setVisible(false)
        end
    end

    self:refreshProperty()
    self.tblRestoreInfo = nil
end

function QuickEquipmentDetailCrownView_v2020:refreshProperty(toBeActivedCrownId)
    local curActCrownId = toBeActivedCrownId and self.crownManager.getCurrentActiveCrownId() or nil
    local tblAllDesValues,tblAllDesValueTails = self.crownManager.getTotalEffect(curActCrownId, toBeActivedCrownId)
    if sizen(tblAllDesValues) > 0 then 
        local data = {}
        for des, val in pairs(tblAllDesValues) do
            local tail = tblAllDesValueTails[des] or ""
            table.insert(data, {
                des = getLang(des),
                value = string.format("%.1f",val)..tail,
            })
        end
        self.ui:setTableViewDataSource("m_tableView", tableReverse(data))
    end
end

function QuickEquipmentDetailCrownView_v2020:onTouchBegan(x, y)
    self.touchMoved = true
    if self.boxSpr and touchInside(self.boxSpr, x, y) then
        self.touchX = x
        self.touchY = y
        self.touchMoved = false
        return true
    end
    return false
end

function QuickEquipmentDetailCrownView_v2020:onTouchMoved(x, y)
    if not self.touchMoved and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 10 then
        self.touchMoved = true
    end
end

function QuickEquipmentDetailCrownView_v2020:onTouchEnded(x, y)
    if not self.touchMoved and self.boxSpr and touchInside(self.boxSpr, x, y) then
        
    end
end

function QuickEquipmentDetailCrownView_v2020:onEnter()
    self:updateView()
    registerScriptObserver(self, self.updateView, "crown.active") 
    -- registerScriptObserver(self, self.onDoNextViewAni, "MSG_CrownNew2doNextViewAni") 
    registerScriptObserver(self, self.updateView, self.crownManager.msg_unlockCrownCommand) 
    registerScriptObserver(self, self.refreshView, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailCrownView_v2020:onExit()
    unregisterScriptObserver(self, "crown.active")
    -- unregisterScriptObserver(self, "MSG_CrownNew2doNextViewAni")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentDetailCrownView_v2020:doBackViewAni()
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

-- function QuickEquipmentDetailCrownView_v2020:doNextViewAni(indexBtn)
--     self.tblRestoreInfo = {}
--     self.tblRestoreInfo.nodeCircleFromPos = cc.p(self.ui.m_nodeBgCircle:getPositionX(),self.ui.m_nodeBgCircle:getPositionY())
--     local toPosx = self.ui.m_nodeCirclePos2:getPositionX()
--     local toPosy = self.ui.m_nodeCirclePos2:getPositionY()
--     local toPos = cc.p(toPosx, toPosy)
--     local move1 = cc.MoveTo:create(0.5, toPos)
--     local scaleTo1 = cc.ScaleTo:create(0.5, 0.5, 0.5)
--     local spawn = cc.Spawn:create(move1,scaleTo1)

--     local function callback( ... )
--         self.crownManager.isFirstTimeOpenCrownMainView = true
--         local view = Drequire("game.crown.CrownMainViewEx"):create(indexBtn)
--         PopupViewController:addPopupInView(view)
--     end 
--     local seq = cc.Sequence:create(spawn, cc.CallFunc:create(callback))
--     self.ui.m_nodeBgCircle:runAction(seq)
--     self.ui.m_nodeBgPar1:setVisible(false)

--     for k=1, 5 do 
--         local node = self.ui["m_crownNode"..k]
--         local btn = self.ui["m_btnCrown"..k]
--         local picNode = self.ui["m_nodePic"..k]
--         if node then 
--             if k == indexBtn then 
--                 local move1 = cc.MoveTo:create(0.5, toPos)
--                 self.tblRestoreInfo.crownFromPos = ccp(node:getPositionX(), node:getPositionY())
--                 node:runAction(move1)
--                 self.tblRestoreInfo.crownNode = node
--             else
--                 fadeOutAllNodes(node, 0)
--                 node:setVisible(false)
--             end
--         end
--     end
--     fadeOutAllNodes(self.ui.m_nodeBottomMain, 0.5)
--     fadeOutAllNodes(self.ui.m_pScale9SpriteBg, 0.5)
-- end

-- function QuickEquipmentDetailCrownView_v2020:onDoNextViewAni(dict)
--     if dict then 
--         local data = dictToLuaTable(dict)
--         if data.crownIndex then 
--             self:doNextViewAni(data.crownIndex)
--         end
--     end
-- end

function QuickEquipmentDetailCrownView_v2020:onSelectCrown(selectCrown)
    if selectCrown == self.m_selectCrown then
        return
    end

    self.m_selectCrown = selectCrown
    self:updateView()
    if self:checkChanged() then
        self.saveBtn:setEnabled(true)
    end
end

function QuickEquipmentDetailCrownView_v2020:doBtnClick(index)
    for k, crown in pairs(self.sourceData) do 
        if crown.index == index then 
            if crown.crownId ~= self.m_selectCrown then 
                local params = {
                    crownId = crown.crownId,
                    callback = function(selectCrown)
                        self:onSelectCrown(selectCrown)
                    end
                }
                local view = Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailCrownActiveView_v2020"):create(params)
                if view then
                    PopupViewController:addPopupView(view)
                end
            elseif crown.orgState == self.crownManager.crownState_notHave then 
                -- local view = Drequire("game.crown.CrownUnlockView"):create(crown)
                -- self.crownManager.unlockFrom=1
                -- PopupViewController:addPopupView(view)
            else
                -- self:doNextViewAni(index)
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("130088")) -- 130088=已激活
            end
            break
        end
    end
end 

function QuickEquipmentDetailCrownView_v2020:onCrown1BtnClicked()
    self:doBtnClick(1)
end

function QuickEquipmentDetailCrownView_v2020:onCrown2BtnClicked()
    self:doBtnClick(2)
end

function QuickEquipmentDetailCrownView_v2020:onCrown3BtnClicked()
    self:doBtnClick(3)
end

function QuickEquipmentDetailCrownView_v2020:onCrown4BtnClicked()
    self:doBtnClick(4)
end
return QuickEquipmentDetailCrownView_v2020
