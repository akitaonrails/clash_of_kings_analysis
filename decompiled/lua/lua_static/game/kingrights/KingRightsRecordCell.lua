KingRightsRecordLuaCell  = KingRightsRecordLuaCell or {}
ccb["KingRightsRecordLuaCell"] = KingRightsRecordLuaCell

local KingRightsRecordCell = class("KingRightsRecordCell", function() return cc.Layer:create() end)
KingRightsRecordCell.__index = KingRightsRecordCell

function KingRightsRecordCell:create(rootPath,idx)
    local node = KingRightsRecordCell.new()
    if node:initView(rootPath,idx) == true then
        return node
    end
    return nil
end

function KingRightsRecordCell:initView(rootPath,idx)
    self.ctrl = require("game.kingrights.KingRightsController").getInstance()
    self.kingRightData = self.ctrl:getKingRightsData()
    local dic1 = CCDictionary:create()
    self.rootPath = rootPath

    if self:init() == true then
        local proxy = cc.CCBProxy:create()
        local ccbiURL = "KingRightsRecordLuaCell.ccbi"
        local node = CCBReaderLoad(ccbiURL,proxy,KingRightsRecordLuaCell)
        if node ~= nil then
            if nil ~= KingRightsRecordLuaCell["m_node1"] then
                self.m_node1 = tolua.cast(KingRightsRecordLuaCell["m_node1"],"cc.Node")
            end
            if self.m_node1 == nil then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_cellBg"] then
                self.m_cellBg = tolua.cast(KingRightsRecordLuaCell["m_cellBg"],"ccui.Scale9Sprite")
            end
            if nil == self.m_cellBg then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_clickBg"] then
                self.m_clickBg = tolua.cast(KingRightsRecordLuaCell["m_clickBg"],"ccui.Scale9Sprite")
            end
            if nil == self.m_clickBg then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_moveNode"] then
                self.m_moveNode = tolua.cast(KingRightsRecordLuaCell["m_moveNode"],"cc.Node")
            end
            if self.m_moveNode == nil then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_icon"] then
                self.m_icon = tolua.cast(KingRightsRecordLuaCell["m_icon"],"cc.Node")
            end
            if self.m_icon == nil then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_arrow"] then
                self.m_arrow = tolua.cast(KingRightsRecordLuaCell["m_arrow"],"cc.Sprite")
            end
            if self.m_arrow == nil then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_contentTxt"] then
                self.m_contentTxt = tolua.cast(KingRightsRecordLuaCell["m_contentTxt"],"cc.Label")
            end
            if nil == self.m_contentTxt then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_node2"] then
                self.m_node2 = tolua.cast(KingRightsRecordLuaCell["m_node2"],"cc.Node")
            end
            if self.m_node2 == nil then
                return false
            end
            if nil ~= KingRightsRecordLuaCell["m_timeTxt"] then
                self.m_timeTxt = tolua.cast(KingRightsRecordLuaCell["m_timeTxt"],"cc.Label")
            end
            if nil == self.m_timeTxt then
                return false
            end
            
            self:addChild(node)
            self:setContentSize(node:getContentSize())
            self.ccbNode = node
            self:setData(idx)
            local function onNodeEvent(event)
                if event == "enter" then
                elseif event == "exit" then
                    self:onExit()
                end
            end
            self.ccbNode:registerScriptHandler(onNodeEvent)
        end
    end

    return true
end

function KingRightsRecordCell:setData(idx)
    local dic1 = CCDictionary:create()
    self.idx = idx
    local krecords = self.ctrl:getKingRightsHisData()
    local data = krecords[self.idx]
    local timestamp = tonumber(data["time"])/1000
    dic1:setObject(CCString:create(tostring(timestamp)), "1")
    -- self.m_timeTxt:setString(CCCommonUtilsForLua:timeStampToDate(timestamp))
    self.m_timeTxt:setString(CCCommonUtilsForLua:comFunc("timeStampToDate", dic1):getCString())
    self.m_contentTxt:setString(self.ctrl:getKingRightsHistory(self.idx))

    local msgHeight = self.m_contentTxt:getContentSize().height
    --print("KingRightsRecordCell:setData " , msgHeight)
    msgHeight =math.max(msgHeight,50)
    local chagneH = msgHeight - 50
    self.m_cellBg:setContentSize(cc.size(640,56+chagneH))
    self.m_cellBg:setAnchorPoint(cc.p(0.5,0))
    self.m_moveNode:setPositionY(chagneH*0.5)
    self.m_node2:setPositionY(41+chagneH)
    self.m_clickBg:setContentSize(cc.size(640,56+chagneH))
    self.m_clickBg:setAnchorPoint(cc.p(0.5,0))
    -- self:setContentSize(cc.size(640,chagneH))
end
function KingRightsRecordCell:onExit()
    local chechV = "2.0.13"
    -- if CCCommonUtilsForLua:checkVersion(chechV) == true then
    local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(chechV)), "1")
    if CCCommonUtilsForLua:comFunc("checkVersion", dic1):getValue() == true then
        local targetPlatform = cc.Application:getInstance():getTargetPlatform()
        if (3 == targetPlatform) then
            releaseLuaResourceForAndroid(self.rootPath .. "/resources/" , "kingrights")
        else
            releaseLuaResource(self.rootPath .. "/resources/kingrights")
        end
    end
    if nil ~= self.ccbNode then
        self.ccbNode:unregisterScriptHandler()
    end
end
function KingRightsRecordCell:touchcheck(touchnode,x,y)
    if nil ~= touchnode:getParent() then
        --print("KingRightsRecordCell:touchInside__1")
        local pos = touchnode:getParent():convertToNodeSpace(cc.p(x,y))
        local rect = touchnode:getBoundingBox()
        --print("KingRightsRecordCell:touchInside__2")
        if cc.rectContainsPoint(rect,pos) == true then
            --print("KingRightsRecordCell:touchInside__3")
            return true
        end
    end
    return false
end
function KingRightsRecordCell:touchInside(x,y)
    local touchInside = self:touchcheck(self.m_cellBg,x,y)
    if touchInside == true then
        return true
    end
    return false
end
function KingRightsRecordCell:getSkillID()
    local krecords = self.ctrl:getKingRightsHisData()
    if krecords ~= nil then
        local krecord = krecords[self.idx]
        if krecord ~= nil and krecord["effType"] ~= nil then
            if tonumber(krecord["effType"]) == 3 then
                if krecord["data"] ~= nil then
                    return tonumber(krecord["data"])
                end
            end
        end
    end
    return 0
end

return KingRightsRecordCell