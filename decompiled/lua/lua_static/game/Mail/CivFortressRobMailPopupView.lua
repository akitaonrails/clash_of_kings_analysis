local CivFortressRobMailPopupView = class("CivFortressRobMailPopupView", function()
    return PopupBaseView:create()
end)

CivFortressRobMailPopupView.__index = CivFortressRobMailPopupView

function CivFortressRobMailPopupView:create(mailUid)
    dump("CivFortressRobMailPopupView:create-----")
    local ret = CivFortressRobMailPopupView.new()
    if ret:initView(mailUid) == false then
    	return nil
    end
    return ret
end

function CivFortressRobMailPopupView:initView(mailUid)
	--初始化界面
	if self:init(true, 1) == false then
        MyPrint("CivFortressRobMailPopupView init error")
        return false
    end

    self.m_mailUid = mailUid

    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("CivFortressRobMailPopupView:init get mail info fail")
        return false
    end
     self.m_mailInfo = mailInfo  

    self:setHDPanelFlag(true)
    self:call("setMailUuid", mailUid)
    local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    self.m_baseScale = 1.0
    ccbiURL = "ccbi/CivFortressRobMailPopupViewCCB.ccbi"
    self.m_bIsPad = m_bIsPad
    local contSize = nil
    if self.m_bIsPad then
        -- ccbiURL = "hdccbi/CivFortressRobMailPopupViewCCB.ccbi"
        self.m_baseScale = 2.4
        contSize = cc.size(640, 852)
        self:setIsHDPanel(true)
        self:setScale(2.4)
    end
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self, nil, contSize)
    if nodeccb == nil then
        MyPrint("CivFortressRobMailPopupView loadccb error")
        return false
    end
    self:setContentSize(nodeccb:getContentSize())
    self:addChild(nodeccb)
    self.ccbNode = nodeccb
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:call("setTouchEnabled", true)

    -- //self.m_titleText:setBMFontFilePath("Arial_Bold_Regular.fnt")
    self.m_timeText:setBMFontFilePath("Arial_Bold_Regular.fnt")
    --//self.m_resTitle:setBMFontFilePath("Arial_Bold_Regular.fnt")

    local t = mailInfo:getProperty("createTime") / 1000
    self.m_timeText:setString(os.date("%Y-%m-%d %H:%M:%S",t))
    --self.m_titleText:setString(mailInfo:getProperty("fromName"))

    self.m_mailTitle:setString(getLang("310243")) 
    self.m_resTitle:setString(getLang("176015")) 


    --图片
    local pic = ""
    if pointType == WorldCityType.Throne or pointType == WorldCityType.Trebuchet or 
        pointType == WorldCityType.Tile_allianceArea or pointType == WorldCityType.tile_flagsbuilding or
        pointType == WorldCityType.tile_Cannon or pointType == WorldCityType.KingdomMiracle
        or pointType ==  WorldCityType.tile_hospital or pointType ==  WorldCityType.tile_shelter
    then
        pic = "Mail_darksoil.png"
    else
        pic = "Mail_zhencha_succeed.png"
    end

    self.m_battlePicNode:removeAllChildren()
    local spr = CCLoadSprite:call("createSprite", pic)
    self.m_battlePicNode:addChild(spr)    

  
    CCCommonUtilsForLua:call("makeBG", self.m_bgNode, getWinSize(), "Mail_diban.png")

    self:refreshView()   

    self.m_nodeArrow:setVisible(false)
    if CCCommonUtilsForLua:isFunOpenByKey("mail_optimize") then
        if mailInfo:getProperty("status") == 0 then
            MailController:call("getInstance"):call("notyfyReadMail", mailUid, mailInfo:getProperty("type"))
        end
        
        local mails = MailController:call("getInstance"):call("getMailList")
        if mails then
            self.mailList = arrayToLuaTable(mails)

            for i,v in ipairs(self.mailList or {}) do
                if self.m_mailUid == v then
                    self.mailIndex = i
                    break
                end
            end

            if self.mailIndex then
                self.m_nodeArrow:setVisible(true)
                if self.mailIndex > 1 then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.m_arrowLeft:runAction(CCRepeatForever:create(seq))
                else
                    self.m_arrowLeft:setVisible(false)
                end

                if self.mailIndex < #self.mailList then
                    local fadeOut = cc.FadeOut:create(1)
                    local fadeIn = cc.FadeIn:create(1)
                    local seq = cc.Sequence:create(fadeOut, fadeIn)
                    self.m_arrowRight:runAction(CCRepeatForever:create(seq))
                else
                    self.m_arrowRight:setVisible(false)
                end
            end
        end
    end   

	return true
end

function CivFortressRobMailPopupView:getData()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("CivFortressRobMailPopupView:getData get mail info fail")
        return
    end

    MailController:call("readMailFromServer", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
end

function CivFortressRobMailPopupView:onEnter()
    registerScriptObserver(self, self.refreshView, "mailContentRead")
    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
end

function CivFortressRobMailPopupView:onExit()
    unregisterScriptObserver(self, "mailContentRead")
end

function CivFortressRobMailPopupView:onTouchBegan(x, y)
    if touchInside(self.m_returnSpr, x, y) then
        return true
    else
        return false
    end
end

function CivFortressRobMailPopupView:onTouchMoved(x, y)
end

function CivFortressRobMailPopupView:onTouchEnded(x, y)

    if touchInside(self.m_returnSpr, x, y) then
        PopupViewController:call("goBackPopupView")        
    end
 
    if touchInside(self.m_playPoint, x, y) then
        Dprint("m_playPoint---",x,y)
        local data = self.m_mailInfo:getProperty("contentsJson")
        if data  then
            local tbl = json.decode(data)
            local point = WorldController:call("getPointByIndex", tonumber(tbl.epId))
             WorldMapView:call("gotoTilePoint", point)  
        end  
   
    
             
    end
end

function CivFortressRobMailPopupView:onAddSaveClick()

    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)  

    if mailInfo == nil then
        MyPrint("CivFortressRobMailPopupView:refreshView get mail info fail")
        return
    end
    if PopupViewController:call("getPlayingInAnim") then
        return
    end
    dump(mailInfo:getProperty("uid"),"mailInfo:getProperty")
    Dprint("ailInfo:getProperty,mailInfo:getProperty---",mailInfo:getProperty("uid"),mailInfo:getProperty("type"))
    if mailInfo:getProperty("save") == 1 then       
        MailController:call("cancelSaveMailFromServer", mailInfo:getProperty("uid"), mailInfo:getProperty("type"))
        mailInfo:setProperty("save",0)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105576")) 
        self.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_unlock.png"), CCControlStateNormal) 
    else       
        MailController:call("saveMailFromServer", mailInfo:getProperty("uid"),mailInfo:getProperty("type"))
        mailInfo:setProperty("save",1)
        LuaController:flyHint("quest_icon_1.png", "", getLang("105575"))  
        self.m_addSaveBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Mail_lock.png"), CCControlStateNormal)
    end
end

function CivFortressRobMailPopupView:onDeleteClick()
    local dialog = YesNoDialog:call("showYesDialog", getLang("105570"),false,cc.CallFunc:create(function() self:onOKDeleteMail() end ), true)
end

function CivFortressRobMailPopupView:onClickHead()   

    local data = self.m_mailInfo:getProperty("contentsJson")
    if data  then
        local tbl = json.decode(data)
        if tbl.uid then
             local dict = CCDictionary:create()
            dict:setObject(CCString:create("GeneralsPopupView"), "name")
            dict:setObject(CCString:create(tbl.uid), "uid")
            LuaController:call("openPopViewInLua", dict)
        end
       
    end   
  
end



function CivFortressRobMailPopupView:onOKDeleteMail()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)
    if mailInfo == nil then
        MyPrint("CivFortressRobMailPopupView:onOKDeleteMail get mail info fail")
        return
    end
    MailController:call("removeMail", mailInfo:getProperty("uid"), tostring(mailInfo:getProperty("type")))
    PopupViewController:call("goBackPopupView")
end



function CivFortressRobMailPopupView:refreshView()
    local mailInfo = MailController:call("getMailInfoByMailUid", self.m_mailUid)   

    if mailInfo == nil then
        MyPrint("CivFortressRobMailPopupView:refreshView get mail info fail")
        return
    end
     local data = mailInfo:getProperty("contentsJson")
     if data == nil then
        return 
     end  
   
     local json = require("CommonLib.dkjson")
     local tbl = json.decode(data) 


    local point = WorldController:call("getPointByIndex", tonumber(tbl.pId))

    self.m_attackText:setString(_lang_2("310245",tostring(point.x), tostring(point.y))) -- 105518=战争发生在（X：{0} Y：{1}）
   
    --掠夺者信息
    ---头像
    self.m_playHeadNode:removeAllChildren()
    local picPath =  mailInfo:getProperty("pic")
    local picVer =  mailInfo:getProperty("picVer")
    local uid = tbl.uid
    local picCircleSpr = PicCircleSprite:call("create", picPath, picVer, uid)
    self.m_playHeadNode:addChild(picCircleSpr)
    -- 名字
    local unioName = tbl.abbr
    local robPlayerName = tbl.name     
    local nameStr = unioName and "(" ..unioName.. ")" or ""
    nameStr = nameStr .. robPlayerName
    self.m_playName:setString(nameStr)

    --坐标
    local pt = WorldController:call("getPointByIndex", tonumber(tbl.epId))
    local posStr = "X:"..tostring(pt.x).." ".."Y:"..tostring(pt.y)
    self.m_playPoint:setString(posStr)

    --提示
    local tipStr =  getLang("310244",nameStr)
    self.m_labelTip:setString(tipStr)

   --失去的物资
    local items = tbl.items

    for i=1,3 do
       if items[i] then
          self["m_ItemNode"..i]:setVisible(true)  
          self["m_itemNum"..i]:setString("-"..items[i].v)

          local itemID = items[i].t
         
          local name = getLang(CCCommonUtilsForLua:call("getPropById", itemID, "name"))
          local pic = CCCommonUtilsForLua:call("getIcon", itemID)       
          
          self["m_itemPic"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
          CCCommonUtilsForLua:setSpriteMaxSize( self["m_itemPic"..i], 51, true)
          self["m_itemName"..i]:setString(name)

       else
            self["m_ItemNode"..i]:setVisible(false)  
        end
    end    
    
end

function CivFortressRobMailPopupView:onClickBtnLeft()
    if self.mailList and self.mailIndex and self.mailIndex > 1 then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex - 1])
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end

function CivFortressRobMailPopupView:onClickBtnRight()
    if self.mailList and self.mailIndex and self.mailIndex < #self.mailList then
        local mailInfo = MailController:call("getMailInfoByMailUid", self.mailList[self.mailIndex + 1])
        if self.mailIndex == #self.mailList - 2 then
            CCSafeNotificationCenter:postNotification("mailreloadmore")
        end
        if mailInfo then
            self:closeSelf()
            MailController:call("showMailPopupFromAnroid", mailInfo)
        end 
    end
end


return CivFortressRobMailPopupView
