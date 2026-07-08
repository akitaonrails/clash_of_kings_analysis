-- @Author: cjh
-- @Desc:   策划送礼
-- @Note:   None

local NewYearGiftbagThree = class("NewYearGiftbagThree", function( )
    return PopupBaseView:create()
 end)


function NewYearGiftbagThree:ctor()
   
end

function NewYearGiftbagThree:create()

    local view = NewYearGiftbagThree.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NewYearGiftbagThree.ccbi",1,nil,true,{'onClickGo'})
    if view:initView() then 
        return view
    end 
end 
function NewYearGiftbagThree:onEnter(  )
   -- UIComponent:call("showPopupView", 1)
    -- self.ui.m_titleTxt:setString(getLang("9900289"))
    -- CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnCall, getLang("5602028"))

    if self.checkUseNewCfg then
        self.ui.m_skyNode:setVisible(true)
        self.ui.m_subNode:setVisible(false)
    end
    local function onTouch(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
end

function NewYearGiftbagThree:onTouchBegan(x, y)
    
    return true
end

function NewYearGiftbagThree:onTouchMoved(x, y)

end

function NewYearGiftbagThree:onTouchEnded(x, y)
    PopupViewController:call("goBackPopupView")
    --gNotifierCenter:trigger("msg_ThemeSky_checkGuide") 
   -- self:call("closeSelf")
end

function NewYearGiftbagThree:initView(  )
    -- utils.requestServer("worshipGodOfWealth.data", nil, nil, function ( tbl )
    --     local tbl = dictToLuaTable(tbl)
    --     print("aa")
    -- end )
    -- self.ui.m_btnCall:setEnabled(false)
    self.m_ctrl = require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance()
    self.checkUseNewCfg = true
    local ret = self.m_ctrl:checkUseNewCfg()
    if ret and tonumber(ret) == 1 then
        self.checkUseNewCfg = true
    end
    if self.checkUseNewCfg then
        self.ui.m_title:setString(getLang(self.m_ctrl.group_para3[1]))
    else
        self.ui.m_nameText:setString(getLang(self.m_ctrl.group_para3[1]))
    end

    local panel_data = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", "57697")

    local  para5 = panel_data.para5
    if para5 then 
        local  datas = string.split(para5,"|")
        
        local  viewTime = self:getTime(datas[2])

        if getTimeStamp() >= viewTime then 
            if self.checkUseNewCfg then
                self.ui.m_descTxt:setString(getLang(datas[1]))
            else
                self.ui.m_contentTxt:setString(getLang(datas[1]))
            end
        else 
            if self.checkUseNewCfg then
                self.ui.m_descTxt:setString(getLang(self.m_ctrl.para4))
            else
                self.ui.m_contentTxt:setString(getLang(self.m_ctrl.para4))
            end
        end 
        
    else 
        
        if self.checkUseNewCfg then
            self.ui.m_descTxt:setString(getLang(self.m_ctrl.para4))
        else
            self.ui.m_contentTxt:setString(getLang(self.m_ctrl.para4))
        end
    end 
   
    CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnGo"], getLang(10010047))
    self:updateTalker()
    return true 
end

function NewYearGiftbagThree:updateTalker()
    if self.checkUseNewCfg then
        local talker = self.m_ctrl:getCurDayTalker()
        if talker and not string.isNilOrEmpty(talker) then
            local sf = CCLoadSprite:call("getSF", talker..".png")
            if sf then
                self.ui.m_talker:setSpriteFrame(sf)
            end
        end
    end
end

function NewYearGiftbagThree:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end
function NewYearGiftbagThree:onClickGo()
    print("onClickGo")
    PopupViewController:call("goBackPopupView") 
end

return NewYearGiftbagThree
