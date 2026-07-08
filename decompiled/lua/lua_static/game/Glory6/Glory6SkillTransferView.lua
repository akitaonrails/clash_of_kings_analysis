local Glory6Manager = require("game.Glory6.Glory6Manager")
Glory6SkillTransferView = class("Glory6SkillTransferView", function()
        return PopupBaseView:create()
    end
)
Glory6SkillTransferView.__index = Glory6SkillTransferView

local cellHeight = 20
local cellWidthSide = 5
local pregressWidth = 465

Glory6SkillTransferCmd = class("Glory6SkillTransferCmd", LuaCommandBase)

------------------------Glory6SkillTransferCmd------------------------
function Glory6SkillTransferCmd.create(toTransferUuid,beTransferedUuid)
    local ret = Glory6SkillTransferCmd.new()
    ret:initWithName("strengthen.transfer")
    ret:putParam("targetArmySkillUuid", CCString:create(toTransferUuid))
    ret:putParam("sourceArmySkillUuid",CCString:create(beTransferedUuid))
    return ret
end

function Glory6SkillTransferCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
    if cmdname ~= "strengthen.transfer" then
        return false
    end
    --dump("Glory6SkillTransferCmd:handleReceive")
    local params = dict:objectForKey("params")
    if nil == params then
        --dump("Glory6SkillTransferCmd.create no params...")
        return true
    end
    params = tolua.cast(params, "CCDictionary")
    local tbl = dictToLuaTable(params)
    dump(tbl,"Glory6SkillTransferCmd:handleReceive")
    if tbl.errorCode and tbl.errorCode ~= "" then
        LuaController:flyHint("", "", getLang(tbl.errorCode))
        return true
    end

    CCSafeNotificationCenter:postNotification("Glory6_strengthen_make",params)
    CCSafeNotificationCenter:postNotification("Glory6_transferView_success")
    return true
end
------------------------------------------ Glory6SkillTransferView Start --------------------------------------------

function Glory6SkillTransferView:create(sourceSkillId,targetSkillId,armyId)
    local view = Glory6SkillTransferView.new()
    Drequire("game.Glory6.Glory6SkillTransferView_ui"):create(view)
    if view:initView(sourceSkillId,targetSkillId,armyId) == false then
        return nil
    end
    return view
end

function Glory6SkillTransferView:initView(sourceSkillId,targetSkillId,armyId)
    if nil == sourceSkillId then
        return false
    end

    CCLoadSprite:call("loadDynamicResourceByName", "goods")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)


    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)

        touchif:registerScriptTouchHandler(onTouch)
    end

    self.m_nowStrenResourceId = 213759 --转化技能所需道具id
    self.m_armyId = armyId
    self.m_origonSkillId = targetSkillId
    self.sourceSkillId = sourceSkillId
    self.m_nowSkillId = Glory6Manager.armyData[self.m_origonSkillId].nowSkillId
    self.m_sourceSkillId = Glory6Manager.armyData[sourceSkillId].nowSkillId
    self.sourceSkillUuid = Glory6Manager.armyData[sourceSkillId].uuid
    self.sourceSkillLevel = Glory6Manager.armyData[sourceSkillId].level
    self.targetSkillUuid = Glory6Manager.armyData[self.m_origonSkillId].uuid

    self.nowUseTransferToolNum = Glory6Manager.transferItemUse
    self.m_nowLevel = tonumber(Glory6Manager.armyData[self.m_origonSkillId].level)
    self.m_preLevel = self.m_nowLevel

    self:initUI()
    return true
end

function Glory6SkillTransferView:initUI()
    local skillPicName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowSkillId),"icon")..".png"
    if skillPicName then
        self.ui.node_skillIcon:addChild(CCLoadSprite:createSprite(skillPicName))
        self.ui.node_skillIcon:setScale(1)
    end

    local sourceSkillPicNmae = CCCommonUtilsForLua:call("getPropById",tostring(self.m_sourceSkillId),"icon")..".png"
    if sourceSkillPicNmae then
        self.ui.node_skillIcon2:addChild(CCLoadSprite:createSprite(sourceSkillPicNmae))
        self.ui.node_skillIcon2:setScale(1)
    end

    local skillName = CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowSkillId),"name")
    self.ui.txt_skillName:setString(getLang(skillName))
    self.ui.node_resourceIcon:removeAllChildren()

    self.ui.txt_strenthBtn:setString(getLang("101725"))
    self.ui.txt_strenthBtn:setPositionY(-3)
    self.ui.m_nameLabel:setString(getLang("101725"))
    self.ui.txt_strenTips:setString(getLang("101728"))     

    local resourceName = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(self.m_nowStrenResourceId), "icon")..".png"

    if resourceName then
        local iconSpr = CCLoadSprite:call("createSprite", resourceName)
        iconSpr:setScale(.55)
        self.ui.node_resourceIcon:addChild(iconSpr)
    end

    self:refreshData()
end

function Glory6SkillTransferView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_longNodeBg0, x, y) then
        self.touch = true
    else
        self.touch = false
    end
    return true
end

function Glory6SkillTransferView:onTouchMoved(x, y)
end

function Glory6SkillTransferView:onTouchEnded(x, y)
    if isTouchInside(self.ui.m_longNodeBg0, x, y) == false and not self.touch then
        self:closeSelf()
    end
end


function Glory6SkillTransferView:onEnter()
    local callbackView = function ()
        self:showCongratulationView()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(callbackView)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "Glory6_transferView_success")
    local close = function ()
        self:closeSelf()
    end
    local handler2 = t:registerHandler(close)
    CCSafeNotificationCenter:registerScriptObserver(self,handler2,"Glory6_transferView_close")
end

function Glory6SkillTransferView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_transferView_success")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "Glory6_transferView_close")
end


function Glory6SkillTransferView:refreshData()
    self.m_nowSkillList = Glory6Manager.armyData[self.m_origonSkillId]
    local nowLevel = self.m_nowSkillList.level

    local nowSkillId = self.m_nowSkillList.nowSkillId
    
    local nowExp = self.m_nowSkillList.exp
    local expAdd = tonumber(CCCommonUtilsForLua:getPropById(nowSkillId,"exp"))

    local getExp = Glory6Manager.transferAddExp
    local upLv = 0
    local tempSkillId = tonumber(nowSkillId)
    while getExp + nowExp >= expAdd do
        if Glory6Manager.isSkillExist(tempSkillId+ 1) then
            upLv = upLv + 1
            getExp = getExp - expAdd
            tempSkillId = tempSkillId + 1
            expAdd = tonumber(CCCommonUtilsForLua:getPropById(tostring(tempSkillId),"exp"))
        else
            break
        end
    end
    local nextLevel = nowLevel + upLv
    local nextSkillId = tostring(tempSkillId)

    self.ui.bnt_strenth:setEnabled(true)
    self.ui.txt_nowLevel:setString(getLang("121995",nowLevel))
    self.ui.txt_nextLevel:setString(getLang("121996",nextLevel))
    self.ui.txt_level:setString("Lv." .. nowLevel)
    if self.m_nowLevel ~= tonumber(nowLevel) then
        self.m_preLevel = self.m_nowLevel
        self.m_nowLevel = tonumber(nowLevel)
        local big = cc.ScaleTo:create(0.1, 2)
        local origon = cc.ScaleTo:create(0.2, 1)
        self.ui.txt_level:runAction(cc.Sequence:create(big, origon))
    end

    self.m_nowSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"desc"),"|")
    self.m_nowSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"num"),"|")
    self.m_nextSkillDescTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(nextSkillId),"desc"),"|")
    self.m_nextSkillDescNumTbl = string.split(CCCommonUtilsForLua:call("getPropById",tostring(nextSkillId),"num"),"|")

    if Glory6Manager.getStrenType(nowSkillId) == StrenType.TopMax then

        nowExp = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"exp"))

        self.ui.txt_nextLevel:setString("")

    end


    self.ui.txt_strenthResourceNum:setVisible(false)

    self.m_AllExp = tonumber(CCCommonUtilsForLua:call("getPropById",tostring(nowSkillId),"exp"))--升级经验要求

    local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_nowStrenResourceId)
    local toolNum
    local nowUseResourceNum
    if toolInfo == nil then
        dump("error TransferToolInfo is nil")
    else
        toolNum = toolInfo:call("getCNT")
        nowUseResourceNum = self.nowUseTransferToolNum
    end


    local hyperText = "<s 18><c fbecb3ff>"..toolNum.."/"..nowUseResourceNum
    if ( tonumber(nowUseResourceNum) > tonumber(toolNum) )then
        hyperText = "<s 18><c fbecb3ff>"..toolNum.."/".."<c ff0000ff>"..nowUseResourceNum
    end
    local dateLabel = IFHyperlinkText:call("create",hyperText,cc.size(self.ui.node_itemNum:getContentSize().width,0),true)
    dateLabel:setAnchorPoint(cc.p(0,0))
    self.ui.node_itemNum:removeAllChildren()
    self.ui.node_itemNum:addChild(dateLabel)
  

    if self.m_nowSkillDescTbl and #self.m_nowSkillDescTbl > 0 and self.m_nowSkillDescNumTbl and #self.m_nowSkillDescNumTbl == #self.m_nowSkillDescTbl then
        local scrollView = cc.ScrollView:create()
        if scrollView ~= nil then
            scrollView:setViewSize(self.ui.node_nowSkillProperty:getContentSize())
            scrollView:setPosition(cc.p(0,0))
            scrollView:setScale(1.0)
            scrollView:ignoreAnchorPointForPosition(true)
            scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

            local cH = self.ui.node_nowSkillProperty:getContentSize().height
            local height = 0
            local mainNode = cc.Node:create();
            for i=1,#self.m_nowSkillDescTbl do
                local tempNumTbl = string.split(self.m_nowSkillDescNumTbl[i],";")--0;0;0
                -- dump(tempNumTbl,"cjy tempNumTbl")
                if tonumber(tempNumTbl[1]) ~= 0 then
                    local txt_skillDesc = ""
                    if #tempNumTbl == 1 then
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1])
                    elseif #tempNumTbl == 2 then 
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2])
                    elseif #tempNumTbl == 3 then 
                        txt_skillDesc = getLang(self.m_nowSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2],tempNumTbl[3])
                    end
                    local cell = self:addLabel(txt_skillDesc,18,cc.c3b(213,187,123),self.ui.node_nowSkillProperty:getContentSize().width - cellWidthSide)
                    if cell then
                        mainNode:addChild(cell)
                        height = height + cellHeight + cell:getContentSize().height
                        cell:setPosition(cc.p(0, 0 - height))
                    end
                end
            end

            scrollView:addChild(mainNode);
            mainNode:setPosition(cc.p(0, height))
            scrollView:setContentSize(CCSize(self.ui.node_nowSkillProperty:getContentSize().width,height))
            scrollView:setContentOffset(CCPoint(0, cH - height))
            self.ui.node_nowSkillProperty:removeAllChildren()
            self.ui.node_nowSkillProperty:addChild(scrollView);
        end
        
        self.ui.node_nextSkillProperty:removeAllChildren()
        self.ui.txt_nextProperty2:setString(getLang(""))

        if Glory6Manager.getStrenType(nowSkillId)  == StrenType.TopMax then
            self.ui.txt_nextProperty2:setString(getLang("5000108"))
        else
            local scrollView1 = cc.ScrollView:create()
            if scrollView1 ~= nil then
                scrollView1:setViewSize(self.ui.node_nextSkillProperty:getContentSize())
                scrollView1:setPosition(cc.p(0,0))
                scrollView1:setScale(1.0)
                scrollView1:ignoreAnchorPointForPosition(true)
                scrollView1:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

                local cH = self.ui.node_nextSkillProperty:getContentSize().height
                local height = 0
                local mainNode = cc.Node:create();
                for i=1,#self.m_nextSkillDescNumTbl do
                    local tempNumTbl = string.split(self.m_nextSkillDescNumTbl[i],";")--0;0;0
                    -- dump(tempNumTbl,"cjy tempNumTbl")
                    if tonumber(tempNumTbl[1]) ~= 0 then
                        local txt_skillDesc = ""
                        if #tempNumTbl == 1 then
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1])
                        elseif #tempNumTbl == 2 then 
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2])
                        elseif #tempNumTbl == 3 then 
                            txt_skillDesc = getLang(self.m_nextSkillDescTbl[i],tempNumTbl[1],tempNumTbl[2],tempNumTbl[3])
                        end

                        local cell = self:addLabel(txt_skillDesc,18,cc.c3b(213,187,123),self.ui.node_nextSkillProperty:getContentSize().width - cellWidthSide)
                        if cell then
                            mainNode:addChild(cell)
                            height = height + cellHeight + cell:getContentSize().height
                            cell:setPosition(cc.p(0, 0 - height))
                        end
                    end
                end

                scrollView1:addChild(mainNode);
                mainNode:setPosition(cc.p(0, height))
                scrollView1:setContentSize(CCSize(self.ui.node_nextSkillProperty:getContentSize().width,height))
                scrollView1:setContentOffset(CCPoint(0, cH - height))
                self.ui.node_nextSkillProperty:addChild(scrollView1);
            end
        end
    end
end


function Glory6SkillTransferView:addLabel(labelText,fontSize,color3b,labelWidth)
    local label = cc.Label:createWithSystemFont(labelText, "Helvetica", fontSize)
    label:setDimensions(labelWidth, 0)
    label:setColor(color3b)
    label:setAnchorPoint(0,0)
    return label
end


function Glory6SkillTransferView:upgradeLevel()
    local addExp = Glory6Manager.transferAddExp
    local nowExp = self.m_nowSkillList.exp

end

function Glory6SkillTransferView:onClickSrenth(  )
    local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_nowStrenResourceId)
    local toolNum
    local nowUseResourceNum
    if toolInfo == nil then
        dump("error TransferToolInfo is nil")
    else
        toolNum = toolInfo:call("getCNT")
        nowUseResourceNum = self.nowUseTransferToolNum
    end

    if Glory6Manager.getStrenType(self.m_nowSkillList.nowSkillId) == StrenType.TopMax then
        LuaController:flyHint("", "", getLang("5000093"))
    elseif nowUseResourceNum > toolNum then
        self:onClickAddResource()       
    else
        local cmd = Glory6SkillTransferCmd.create(tostring(self.targetSkillUuid),tostring(self.sourceSkillUuid))                
        cmd:send()
    end
end

function Glory6SkillTransferView:closeSelf()
    tolua.cast(self, "PopupBaseView")
    self:call("closeSelf")
    CCSafeNotificationCenter:postNotification("Glory6_transfer_close")
end

function Glory6SkillTransferView:showCongratulationView()

    local level = self.sourceSkillLevel
    local sourceSkillName = getLang(CCCommonUtilsForLua:call("getPropById",tostring(self.m_sourceSkillId),"name"))
    
    local armyName = getLang(CCCommonUtilsForLua:call("getPropById",self.m_armyId,"name"))
    local targetSkillName = getLang(CCCommonUtilsForLua:call("getPropById",tostring(self.m_nowSkillId),"name"))
    
    local param={}
    param.txt1 = getLang("101734",tostring(level),sourceSkillName)
    param.txt2 = getLang("101741",armyName,targetSkillName)
    local view = Drequire("game.Glory6.Glory6SkillTransferSuccessView"):create(param,self)
    PopupViewController:call("addPopupView", view)

end


function Glory6SkillTransferView:onClickAddResource()
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    local toolId = self.m_nowStrenResourceId
    local view = ItemGetMethodView:create(toolId)
    PopupViewController:call("addPopupView", view)
end
return Glory6SkillTransferView
