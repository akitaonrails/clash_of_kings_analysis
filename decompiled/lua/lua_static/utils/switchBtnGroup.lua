-- @Author: tangwen
-- @Date:   2019-06-04 14:49:43
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-26 14:05:45

--[[
    switch btn 组
]]

local ParHandle = {}

local switchBtnGroup = class("switchBtnGroup",cc.Node)

function switchBtnGroup.create(btn_cfg,callback,toggleGray)

    local ret = switchBtnGroup.new()
    ret:initWithParam(btn_cfg,callback,toggleGray,isReadyView)
    return ret
end

function switchBtnGroup:initWithParam(btn_cfg,callback,toggleGray)
    self.m_btn_names = btn_cfg.btn_names
    self.btnBinds = btn_cfg.btnBinds

    self.m_btn_num = not table.isNilOrEmpty(self.m_btn_names) and #self.m_btn_names or 2
    self.m_size_cfg = btn_cfg.size_cfg or {640,67,320}
    self.m_btn_width = self.m_size_cfg[3]
    self.m_font_cfg = btn_cfg.fc_cfg or {cc.c3b(255, 255, 255),20}
    self.m_callback = callback
    self.m_toggleGray = toggleGray

    self.m_parKey = btn_cfg.parKey
    self.m_oneTimeFlag = btn_cfg.oneTimeFlag

    self.m_bgName = btn_cfg.btn_bg
    self.m_ui_arr = {}
    self.m_btns = {}
    local initIdx = btn_cfg.initIdx or 1
    self.m_initIdx = initIdx
    
    self.isReadyView = btn_cfg.isRedView or true
    self:_makeEdgeLine()
    self:_makeScrollView()
    self:handleOneTimeFlag()
    self:highLight(initIdx)
end

function switchBtnGroup:handleOneTimeFlag(  )
    if not table.isNilOrEmpty( self.m_oneTimeFlag ) then
        self.m_oneTimeFlags = {}
        for i,v in ipairs(self.m_btns) do
            local of = utils.getExtendClass( "localOneTimeFlag" ):create("switchbg_" .. self.m_oneTimeFlag[i],
                0xffffff)
            if of:canSetOneDayFlagTrue() then
                local rd = utils.getExtendClass( "redDot" ):create()
                v:addChild(rd)

                local vs = v:getContentSize(  )
                rd:setPosition( cc.p(vs.width - 10,vs.height - 6) )
                v.m_redDot = rd
            end

            table.insert(self.m_oneTimeFlags,of)
        end
    end
end

function switchBtnGroup:_makePars( btn )
    local hd = ParHandle[self.m_parKey]
    if hd then
        hd(btn,self)
    end
end

function switchBtnGroup:getInnerContainerPosX(  )
    return self.m_scroll:getChildren()[1]:getPositionX()
end

function switchBtnGroup:_makeScrollView(  )
    local ts = cc.size(self.m_size_cfg[1],self.m_size_cfg[2])

    local tn = cc.ScrollView:create()
    tn:setViewSize(ts)
    tn:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    tn:setClippingToBounds(true)
    tn:setBounceable(false)

    local sw = math.max(self.m_btn_num * self.m_btn_width , ts.width)
    tn:setContentSize(cc.size(sw,ts.height))
    tn:setPosition(cc.p(-ts.width/2,-ts.height/2))
    self:addChild(tn)
    self.m_scroll = tn

    local hy = ts.height/2
    local start_x = 0--self.m_btn_width/2

    local fc,fs = unpack(self.m_font_cfg)
    local sh_y

    local yeqian1 =  self.m_bgName ~= nil and  self.m_bgName[1] or "BTN_yeqian02.png"
    local yeqian2 =  self.m_bgName ~= nil and  self.m_bgName[2] or "BTN_yeqian01.png"
    for i=1,self.m_btn_num do
        local btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', yeqian1))
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', yeqian1), CCControlStateHighlighted)
        btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', yeqian2), CCControlStateDisabled)
        btn:addHandleOfControlEvent(handler(self,self.onClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        btn:addHandleOfControlEvent(function ( pSender,event_type )
            self.m_cur_px = self:getInnerContainerPosX()
        end, cc.CONTROL_EVENTTYPE_TOUCH_DOWN)
        btn:setTag(i)

        btn:setPosition(cc.p(start_x + (i-1)*self.m_btn_width,0 ))
        local btnSize = cc.size(self.m_btn_width,ts.height)
        btn:setPreferredSize(btnSize)
        btn:setSwallowsTouches(false)
        btn:setZoomOnTouchDown(false)

        self:_makePars(btn)
        tn:addChild(btn)

        if self.btnBinds ~= nil then 
            if self.btnBinds[i] ~= nil then 
                LuaScriptGuideController:getInstance():addUI(self.btnBinds[i], btn)
            end
        end

        local btn_txt = self.m_btn_names and self.m_btn_names[i]

        if btn_txt then
            -- CCCommonUtilsForLua:setButtonTitle(btn, self.m_btn_names[i])

            local t_name = nil
            if fc and fs then
                t_name = cc.LabelTTF:create("", "Helvetica", fs)
                t_name:setColor(fc)
                t_name:setPosition(cc.p(btnSize.width/2,btnSize.height/2))
                -- t_name:setAnchorPoint(cc.p(1,0))

                t_name:setHorizontalAlignment(cc.EXT_ALIGNMENT_CENTER)
                t_name:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
                t_name:setDimensions(cc.size(btnSize.width,0))

                t_name:setString(btn_txt)
                t_name:setContentSize( btnSize )
                btn:addChild(t_name,999)
                btn.m_btnTxt = t_name
            end

        end

        table.insert(self.m_btns,btn)

        if i < self.m_btn_num then
            local splitLine = CCLoadSprite:call("createSprite", "DEC_fengexian03.png")
            if not sh_y then
                local sh = splitLine:getContentSize().height
                sh_y = ts.height / sh
            end
            splitLine:setScaleY(sh_y)
            splitLine:setPositionX(i * self.m_btn_width)
            tn:addChild(splitLine,1)

            table.insert(self.m_ui_arr,splitLine)
        end
    end
end

function switchBtnGroup:_makeEdgeLine(  )

    local ts = cc.size(self.m_size_cfg[1],4)
    local half_h = math.ceil(self.m_size_cfg[2]/2)
    for i=1,2 do
        local tr = CCLoadSprite:call("createScale9Sprite", "DEC_fengexian02.png")
        tr:setContentSize(ts)
        self:addChild(tr)
        tr:setPositionY(i==1 and (half_h) or (-half_h))
        -- tr:setPositionY(i==1 and 10 or -10)
        self:addChild(tr,1)
        table.insert(self.m_ui_arr,tr)
    end
end

function switchBtnGroup:onClick( pSender )
    local prev_px = self.m_cur_px
    self.m_cur_px = nil
    if prev_px then
        local px = self:getInnerContainerPosX()
        if math.abs(px - prev_px) > 10 then
            return
        end
    end
    local i = pSender:getTag()
    if i then
        self:highLight(i)
    end
end

function switchBtnGroup:highLightBtnTxt( idx )
    for i,v in ipairs(self.m_btns) do
        local txt = v.m_btnTxt
        if txt then
            txt:setColor(idx == i and cc.c3b(255,255,255) or cc.c3b(147, 147, 147))
        end
    end
end

function switchBtnGroup:highLight( idx )
    if self.m_curHightIdx == idx then
        return
    end

    self.m_curHightIdx = idx

    for i,v in ipairs(self.m_btns) do
        v:setEnabled(i ~= idx)
        self:showPars(v,i == idx and #self.m_btns > 1)
    end

    if self.m_btns[idx].m_redDot then
        self.m_btns[idx].m_redDot:setVisible( false )

        local _ = self.m_oneTimeFlags and self.m_oneTimeFlags[idx] and 
        self.m_oneTimeFlags[idx]:setFlagFalse()
    end

    if self.m_callback then
        self.m_callback(idx)
    end

    if self.m_toggleGray then
        self:highLightBtnTxt(idx)
    end
end

function switchBtnGroup:getBtns(  )
    return self.m_btns
end

function switchBtnGroup:getUIArr(  )
    return self.m_ui_arr
end

function switchBtnGroup:showPars( btn,isVisi )
    if table.isNilOrEmpty( btn.m_pars ) then
        return
    end

    for _,v in ipairs(btn.m_pars) do
        v:setVisible( isVisi )
        if isVisi then
            v:resetSystem()
        else
            v:stopSystem()
        end
    end
end

ParHandle['BlackFriday2019'] = function ( btn,self )
    local bs = btn:getContentSize(  )
    local center = cc.p(bs.width/2,bs.height/2)
    local tblParticle = {
        {"heiwuguang.plist",{center.x,center.y}},
        {"heiwulizi.plist",{center.x,center.y}},
        {"yellowguangbian.plist",{center.x,0}},
    }
    local t_scale = #self.m_btn_names == 3 and 1 or 0.78
    local pars = {}
    for i,v in ipairs(tblParticle) do
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/" .. v[1]
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            particle:setPosition(unpack(v[2]))
            particle:setContentSize(999999,9999999)
            particle:setVisible(false)
            particle:stopSystem()
            particle:setScaleX(t_scale)
            btn:addChild(particle,2)
            table.insert(pars,particle)
        end
    end
    btn.m_pars = pars
end

return switchBtnGroup