KingRightsLuaCell  = KingRightsLuaCell or {}
ccb["KingRightsLuaCell"] = KingRightsLuaCell

local KingRightsCell = class("KingRightsCell", function() return cc.Layer:create() end )
KingRightsCell.__index = KingRightsCell
function KingRightsCell:create(rootPath,tab,subtab,idx)
    local node = KingRightsCell.new()
    if node:initView(rootPath,tab,subtab,idx) == true then
        return node
    end
    return nil
end
function KingRightsCell:initView(rootPath,tab,subtab,idx)
    CCLoadSprite:call("loadDynamicResourceByName", "Kingrights_face")
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()

    --print("KingRightsCell:initView")
    self.rootPath = rootPath
    self.bschedule = false
    if self:init() == true then
        local  proxy = cc.CCBProxy:create()
        KingRightsLuaCell[idx] = {}

        KingRightsLuaCell[idx].onClickNormal1Btn = function()
            -- print "KingRightsLuaCell.onClickNormal1Btn"
            -- print "self.skillid"
            -- print(self.skillid)
            -- if true then
            --     return
            -- end
            local isDonate = false
            if self.tab == 1 then
                if subtab == 1 then
                    isDonate = true
                    self.ctrl:reqSendUseSkill(self.skillid,0,"")
                end
            end
            if isDonate == false then
                local view = KingRightsNewTipView:create(rootPath,self.skillid)
                if view ~= nil then
                    -- PopupViewController:getInstance():addPopupView(view)
                    local vdic = CCDictionary:create()
                    vdic:setObject(view, "1")
                    PopupViewController:comFunc("addPopupInView", vdic)
                end
            end
        end
        local ccbiURL = "KingRightsLuaCell.ccbi"
        local node = CCBReaderLoad(ccbiURL,proxy,KingRightsLuaCell[idx])
        if node ~= nil then
            if nil ~= KingRightsLuaCell[idx]["m_NodeOther"] then
                self.m_NodeOther = tolua.cast(KingRightsLuaCell[idx]["m_NodeOther"],"cc.Node")
            end
            if nil == self.m_NodeOther then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_NodeRed"] then
                self.m_NodeRed = tolua.cast(KingRightsLuaCell[idx]["m_NodeRed"],"cc.Node")
            end
            if nil == self.m_NodeRed then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_NodeBlue"] then
                self.m_NodeBlue = tolua.cast(KingRightsLuaCell[idx]["m_NodeBlue"],"cc.Node")
            end
            if nil == self.m_NodeBlue then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeCD"] then
                self.m_nodeCD = tolua.cast(KingRightsLuaCell[idx]["m_nodeCD"],"cc.Node")
            end
            if nil == self.m_nodeCD then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_NodeNormal1"] then
                self.m_NodeNormal1 = tolua.cast(KingRightsLuaCell[idx]["m_NodeNormal1"],"cc.Node")
            end
            if self.m_NodeNormal1 == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeNormal1Content"] then
                self.m_nodeNormal1Content = tolua.cast(KingRightsLuaCell[idx]["m_nodeNormal1Content"],"cc.Node")
            end
            if self.m_nodeNormal1Content == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeNormal1Pic"] then
                self.m_nodeNormal1Pic = tolua.cast(KingRightsLuaCell[idx]["m_nodeNormal1Pic"],"cc.Node")
            end
            if self.m_nodeNormal1Pic == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_lblNormal1Name"] then
                self.m_lblNormal1Name = tolua.cast(KingRightsLuaCell[idx]["m_lblNormal1Name"],"cc.Label")
            end
            if nil == self.m_lblNormal1Name then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeNormal1Icon"] then
                self.m_nodeNormal1Icon = tolua.cast(KingRightsLuaCell[idx]["m_nodeNormal1Icon"],"cc.Node")
            end
            if self.m_nodeNormal1Icon == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_lblNormal1Des"] then
                self.m_lblNormal1Des = tolua.cast(KingRightsLuaCell[idx]["m_lblNormal1Des"],"cc.Label")
            end
            if nil == self.m_lblNormal1Des then
                return false
            end
            
            if nil ~= KingRightsLuaCell[idx]["m_btnNormal1"] then
                self.m_btnNormal1 = tolua.cast(KingRightsLuaCell[idx]["m_btnNormal1"],"cc.ControlButton")
            end
            if self.m_btnNormal1 == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_btnNormal2"] then
                self.m_btnNormal2 = tolua.cast(KingRightsLuaCell[idx]["m_btnNormal2"],"cc.ControlButton")
            end
            if self.m_btnNormal2 == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeNormal1Bar"] then
                self.m_nodeNormal1Bar = tolua.cast(KingRightsLuaCell[idx]["m_nodeNormal1Bar"],"cc.Node")
            end
            if self.m_nodeNormal1Bar == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_nodeBar"] then
                self.m_nodeBar = tolua.cast(KingRightsLuaCell[idx]["m_nodeBar"],"cc.Node")
            end
            if self.m_nodeBar == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_progress"] then
                self.m_progress = tolua.cast(KingRightsLuaCell[idx]["m_progress"],"ccui.Scale9Sprite")
            end
            if nil == self.m_progress then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_progress1"] then
                self.m_progress1 = tolua.cast(KingRightsLuaCell[idx]["m_progress1"],"ccui.Scale9Sprite")
            end
            if nil == self.m_progress1 then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_proTxt"] then
                self.m_proTxt = tolua.cast(KingRightsLuaCell[idx]["m_proTxt"],"cc.Label")
            end
            if nil == self.m_proTxt then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_cdTxt"] then
                self.m_cdTxt = tolua.cast(KingRightsLuaCell[idx]["m_cdTxt"],"cc.Label")
            end
            if nil == self.m_cdTxt then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_touchNode"] then
                self.m_touchNode = tolua.cast(KingRightsLuaCell[idx]["m_touchNode"],"cc.Node")
            end
            if self.m_touchNode == nil then
                return false
            end
            if nil ~= KingRightsLuaCell[idx]["m_touchNode1"] then
                self.m_touchNode1 = tolua.cast(KingRightsLuaCell[idx]["m_touchNode1"],"cc.Node")
            end
            if self.m_touchNode1 == nil then
                return false
            end
            self:addChild(node)
            self:setContentSize(node:getContentSize())
            self.ccbNode = node

            self:setData(tab,subtab,idx)
            local function onNodeEvent(event)
                if event == "enter" then
                elseif event == "exit" then
                    self:onExit()
                end
            end
            self.ccbNode:registerScriptHandler(onNodeEvent)

            local function onBackCMDData( ref )
                -- if self.m_nodeNormal1Bar:isVisible() == true then
                    self:setData(self.tab,self.subtab,self.idx)
                -- end
            end
            local handler = self:registerHandler(onBackCMDData)
            -- CCSafeNotificationCenter:sharedNotificationCenter():registerScriptObserver(self, handler, "kingrights.data.update")
            local tdic = CCDictionary:create()
            tdic:setObject(self, "1")
            tdic:setObject(CCInteger:create(tonumber(handler)), "2")
            tdic:setObject(CCString:create(tostring("kingrights.data.update")), "3")
            CCSafeNotificationCenter:comFunc("registerScriptObserver", tdic)
        end
    end
    return true
end

function KingRightsCell:setData(tab,subtab,idx)
    self.tab = tab
    self.subtab = subtab
    self.idx = idx
    self.skillid = "0"
    self.canUse = true
    local kingRightsUI = self.ctrl:getKingRightsUI()
    local kingRightsUITab = kingRightsUI[self.tab]
    if self.tab == 3 then
        if kingRightsUITab ~= nil and kingRightsUITab[idx] ~= nil then
            local kingUI = tostring(kingRightsUITab[idx])
            local a,b = self.ctrl:getKingRightsSkillAndState(kingUI)
            self.skillid = a
            self.canUse = b
        end
        self.m_NodeRed:setVisible(false)
        self.m_NodeBlue:setVisible(false)
        self.m_NodeOther:setVisible(true)
        self.m_btnNormal2:setVisible(true)
        self.m_btnNormal1:setVisible(false)
        self.m_lblNormal1Des:setDimensions(450,0)
    else
    	if self.tab == 1 then
    		if self.subtab == 1 then
    			self.m_NodeRed:setVisible(true)
    			self.m_NodeBlue:setVisible(false)
                self.m_NodeOther:setVisible(false)

                -- CCCommonUtilsForLua:setButtonTitle(self.m_btnNormal1,LuaController:getLang("146009"))
                local tdic = CCDictionary:create()
                tdic:setObject(self.m_btnNormal1, "1")
                local tdic1 = CCDictionary:create()
                tdic1:setObject(CCString:create(tostring("146009")), "1")
                local pStr = LuaController:comFunc("getLang", tdic1)
                tdic:setObject(pStr, "2")
                CCCommonUtilsForLua:comFunc("setButtonTitle", tdic)

                self.m_btnNormal2:setVisible(false)
                self.m_btnNormal1:setVisible(true)
                self.m_lblNormal1Des:setDimensions(370,0)
    		elseif self.subtab == 2 then
    			self.m_NodeRed:setVisible(false)
    			self.m_NodeBlue:setVisible(true)
                self.m_NodeOther:setVisible(false)
                -- CCCommonUtilsForLua:setButtonTitle(self.m_btnNormal1,LuaController:getLang("146010"))
                self.m_btnNormal2:setVisible(true)
                self.m_btnNormal1:setVisible(false)
                self.m_lblNormal1Des:setDimensions(450,0)
    		end
    	else
            self.m_NodeRed:setVisible(false)
    		self.m_NodeBlue:setVisible(false)
            self.m_NodeOther:setVisible(true)
            self.m_btnNormal2:setVisible(true)
            self.m_btnNormal1:setVisible(false)
            self.m_lblNormal1Des:setDimensions(450,0)
    	end
        if kingRightsUITab ~= nil and kingRightsUITab[self.subtab] ~= nil then
            if kingRightsUITab[self.subtab][idx] ~= nil then
                local kingUI1 = tostring(kingRightsUITab[self.subtab][idx])
                local c,d = self.ctrl:getKingRightsSkillAndState(kingUI1)
                self.skillid = c
                self.canUse = d
            end
        end
    end
    self.localData = nil
    self.serverData = nil
    if tonumber(self.skillid) > 0 then
        self.localData = self.ctrl:getKingRightsSkillCfgById(self.skillid)
        local kingRightData = self.ctrl:getKingRightsData()
        self.serverData = kingRightData["kssn"][self.skillid]
    end

    self.m_nodeNormal1Pic:removeAllChildren(true)
    if self.localData ~= nil then
        local sName,sTip = self.ctrl:getKingRightsSkillTip(self.skillid,false)
        local tdic = CCDictionary:create()
        tdic:setObject(CCString:create(tostring(sName)), "1")
        local pStr = LuaController:comFunc("getLang", tdic)
        self.m_lblNormal1Name:setString(pStr:getCString())
        -- self.m_lblNormal1Name:setString(LuaController:getLang(sName))
        self.m_lblNormal1Des:setString(sTip)
        local icon = tostring(self.localData["icon"])
        if icon ~= "" then
        	icon = icon .. ".png"
        	-- local sprIcon = CCLoadSprite:createSprite(icon)
            local dic3 = CCDictionary:create()
            dic3:setObject(CCString:create(tostring(icon)), "1")
            local sprIcon = CCLoadSprite:comFunc("createSprite", dic3)
        	self.m_nodeNormal1Pic:addChild(sprIcon)
       	end 
        if tostring(self.localData["needToRelease"]) == "0" then
            self.m_nodeNormal1Bar:setVisible(false)
        else
            if self.canUse == true then
                local needV,hasV,danateT,isValidate = self.ctrl:getKingrightsNeedToRelease(self.localData,self.serverData)
                local barMaxSize = self.m_nodeBar:getContentSize()
                local donateArr = #(danateT)
                if donateArr > 0 then
                    if isValidate == true then
                        self.m_proTxt:setColor(cc.c3b(239, 193, 28))
                        self.m_progress:setVisible(false)

                        local dic1 = CCDictionary:create()
                        dic1:setObject(CCString:create(tostring("146348")), "1")
                        local pStr1 = LuaController:comFunc("getLang", dic1)
                        local str = pStr:getCString()
                        local str1 = pStr1:getCString()
                        self.m_lblNormal1Name:setString(tostring(str) .. tostring(str1))
                        -- self.m_lblNormal1Name:setString(LuaController:getLang(sName) .. "( " .. LuaController:getLang("146348") .. " )")
                        
                        self.m_nodeNormal1Bar:setVisible(true)
                        self.m_btnNormal1:setVisible(false)
                        self.m_btnNormal2:setVisible(true)
                    else
                        self.m_proTxt:setColor(cc.c3b(175, 223, 0))
                        self.m_progress1:setVisible(false)
                        if needV > 0 then
                            local percent = math.min((hasV/needV) * barMaxSize.width,barMaxSize.width)
                            if percent > 5 then
                                self.m_progress:setContentSize(cc.size(percent,barMaxSize.height))
                                if self.m_progress:isVisible() == false then
                                    self.m_progress:setVisible(true)
                                end
                            else
                                self.m_progress:setVisible(false)
                            end
                            self.m_proTxt:setString(tostring(math.floor(hasV/needV*100)).."%")
                            self.m_nodeNormal1Bar:setVisible(true)
                        else
                            self.m_nodeNormal1Bar:setVisible(false)
                        end
                        self.m_btnNormal1:setVisible(false)
                        self.m_btnNormal2:setVisible(true)
                    end
                else
                    self.m_nodeNormal1Bar:setVisible(false)
                end
            else
                self.m_nodeNormal1Bar:setVisible(false)
            end
        end
    end
    --print("KingRightsCell:setData___20")
    self:updateCDLabel()
    --print("KingRightsCell:setData___30")
    if self.m_btnNormal1:isVisible() == true then
        local check,skCate,cost,have = self.ctrl:checkKingrightsPrivilige(self.localData,self.serverData,0)
        local dic1 = CCDictionary:create()
        dic1:setObject(self.m_btnNormal1, "1")
        local dic2 = CCDictionary:create()
        if check == 1 then
            if self.canUse == true then
                dic2:setObject(CCString:create(tostring("102137")), "1")
                -- CCCommonUtilsForLua:setButtonTitle(self.m_btnNormal1,LuaController:getLang("102137"))
            else
                dic2:setObject(CCString:create(tostring("119011")), "1")
                -- CCCommonUtilsForLua:setButtonTitle(self.m_btnNormal1,LuaController:getLang("119011"))
            end
        else
            dic2:setObject(CCString:create(tostring("119011")), "1")
            -- CCCommonUtilsForLua:setButtonTitle(self.m_btnNormal1,LuaController:getLang("119011"))
        end
        local pStr1 = LuaController:comFunc("getLang", dic2)
        dic1:setObject(pStr1, "2")
        CCCommonUtilsForLua:comFunc("setButtonTitle", dic1)
    end
    --print("KingRightsCell:setData___40")
end
function KingRightsCell:onExit()
    local chechV = "2.0.13"
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring("2.0.13")), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(self.rootPath .. "/resources/" , "kingrights")
        else
            releaseLuaResource(self.rootPath .. "/resources/kingrights")
        end
    end
    -- CCSafeNotificationCenter:sharedNotificationCenter():unregisterScriptObserver(self, "kingrights.data.update")
    dic1:setObject(self, "1")
    dic1:setObject(CCString:create(tostring("kingrights.data.update")), "2")
    CCSafeNotificationCenter:comFunc("unregisterScriptObserver", dic1)
    self.m_nodeCD:stopAllActions()
    KingRightsCell.onClickNormal1Btn=nil
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end
function KingRightsCell:scheduleBack()
    self:updateCDLabel()
end
function KingRightsCell:updateCDLabel()
    if self.serverData ~= nil then
        if self.serverData["cd"] ~= nil then
            if tonumber(self.serverData["cd"])>0 then
                local cdtime = tonumber(self.serverData["cd"]) / 1000
                -- local nT = GlobalData:shared():getTimeStamp()
                local nT = tonumber(GlobalData:comFunc("getTimeStamp", 0):getCString())
                local lastTime = cdtime - nT
                if lastTime > 0 then
                    if self.m_nodeCD:isVisible() == false then
                        self.m_nodeCD:setVisible(true)
                    end
                    local dic1 = CCDictionary:create()
                    dic1:setObject(CCInteger:create(tonumber(lastTime)), "1")
                    local pStr1 = LuaController:comFunc("getSECLang", dic1)
                    local timeStr = pStr1:getCString()
                    -- local timeStr = LuaController:getSECLang(lastTime)
                    self.m_cdTxt:setString(timeStr)
                    self.m_cdTxt:setColor(cc.c3b(255, 0, 0))
                    if self.bschedule == false then
                        self.bschedule = true
                        schedule(self.m_nodeCD,scheduleDealWithFunc({target = self}),1) 
                    end
                else
                    if self.bschedule == true then
                        self.bschedule = false
                        self.m_nodeCD:stopAllActions()
                    end
                   self.m_nodeCD:setVisible(false) 
                end
                return
            end
        end
        self.m_nodeCD:setVisible(false) 
        if self.localData ~= nil then
            if self.localData["effectTime"] ~= nil then
                if self.serverData["et"] ~= nil then
                    if tonumber(self.serverData["et"])>0 then
                        local ettime = tonumber(self.serverData["et"]) / 1000
                        -- local nT = GlobalData:shared():getTimeStamp()
                        local nT = GlobalData:comFunc("getTimeStamp", 0):intValue()
                        local lastTime = ettime - nT
                        --print("effectTime__",ettime,nT,lastTime)
                        if lastTime > 0 then
                            -- local timeStr = LuaController:getSECLang(lastTime)
                            local dic1 = CCDictionary:create()
                            dic1:setObject(CCInteger:create(tonumber(lastTime)), "1")
                            local pStr1 = LuaController:comFunc("getSECLang", dic1)
                            local timeStr = pStr1:getCString()
                            self.m_proTxt:setString(timeStr)
                            local maxL = tonumber(self.localData["effectTime"]) * 60
                            if maxL > 0 then
                                local barMaxSize = self.m_nodeBar:getContentSize()
                                local percent = math.min((lastTime/maxL) * barMaxSize.width,barMaxSize.width) 
                                if percent > 5 then
                                    self.m_progress1:setContentSize(cc.size(percent,barMaxSize.height))
                                    if self.m_progress1:isVisible() == false then
                                        self.m_progress1:setVisible(true)
                                    end
                                else
                                    self.m_progress1:setVisible(false)
                                end
                            else
                                self.m_progress1:setVisible(false)
                            end
                            if self.bschedule == false then
                                self.bschedule = true
                                schedule(self.m_nodeCD,scheduleDealWithFunc({target = self}),1) 
                            end
                        else
                            if self.bschedule == true then
                                self.bschedule = false
                                self.m_nodeCD:stopAllActions()
                                self:setData(self.tab,self.subtab,self.idx)
                            end
                        end
                        return
                    end
                end
            end
        end
    end
    if self.bschedule == true then
        self.bschedule = false
        self.m_nodeCD:stopAllActions()
    end
    self.m_nodeCD:setVisible(false)
end
function KingRightsCell:touchcheck(touchnode,x,y)
    if nil ~= touchnode:getParent() then
        local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = touchnode:getBoundingBox()
        if cc.rectContainsPoint(rect,pos) == true then
            return true
        else
            return false
        end
    end
    return false
end
function KingRightsCell:touchInside(x,y)
    -- body
    if self.tab == 1 then
        if self.subtab == 1 then
            if self:touchcheck(self.m_touchNode,x,y) == true then
                return true
            else 
                return false
            end
        end
    end
    if self:touchcheck(self.m_touchNode1,x,y) == true then
        return true
    else 
        return false
    end
    return false
end
function KingRightsCell:getSkillID()
    -- body
    return self.skillid
end

return KingRightsCell