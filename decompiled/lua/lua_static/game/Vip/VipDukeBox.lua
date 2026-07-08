-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-27 18:33:54

--[[
    描述:bmfont 倒计时
    对外接口:
]]

local VipDukeBox = class("VipDukeBox",cc.Node)


local VipDukeBoxImpl = class("VipDukeBoxImpl",cc.Node)

function VipDukeBoxImpl:ctor(  )
    utils.loadCCB(self,'ccbi/VipDukeBoxStrip.ccbi')
    self:setToPriceMode(false)

    -- test
    -- self.m_bg:setVisible( false )

    self.m_btn1:addHandleOfControlEvent(utils.handler( self, self.onBtn1Click, self.m_btn1 ) , cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    self.m_touchBtn:addHandleOfControlEvent(utils.handler( self, self.onBtn2Click, self.m_touchBtn ) , cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
end

function VipDukeBoxImpl:showRewardListView( tbl )
    local view = utils.showRewardListView(tbl)
    if not view then
        return
    end
    view.onTouchEnded = function ()
    end
	PopupViewController:call("addPopupView", view)
end

function VipDukeBoxImpl:onBtn2Click( pSender )
    local btn_cfg = self.m_data.btn_cfg
    if table.isNilOrEmpty( btn_cfg ) then
        return
    end

    local tbl = nil
    local key = btn_cfg.key
    if key == "duke_pay_box" then
        if not self.m_data.libao_info then
            return
        end
        tbl = {
            rewardId = "",
            reward = LiBaoController.getInstance():getRewardArryByLibaoItems(self.m_data.libao_info),
        }
        self:showRewardListView(tbl)
    elseif key == "duke_free_box" then
        if not string.isNilOrEmpty(self.m_data.dailyReward) then
            self:getRewardRequester():startReqIds({self.m_data.dailyReward})
        end
    end
end

function VipDukeBoxImpl:getRewardRequester()
    local rewardRequster = utils.getReqMultiRewardImplClass():new()
    rewardRequster.onGetRewardDetailBack = function ( rewardRequsterSelf,data,fromType )
        self:onGetRewardDetailBack(data,fromType)
    end
    return rewardRequster
end

function VipDukeBoxImpl:onGetRewardDetailBack(data,fromType)
    if table.isNilOrEmpty(data) then
    	return 
    end
    local tbl = {rewardId = data[1].id,reward = data[1].data}
    self:showRewardListView(tbl)
end

function VipDukeBoxImpl:onBtn1Click( pSender )
    if utils.delayClickBtn(pSender,1) then
        return
    end

    local btn_cfg = self.m_data.btn_cfg
    if table.isNilOrEmpty( btn_cfg ) then
        return
    end

    local key = btn_cfg.key

    if key == 'vip_free_box' then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local SVIPLevel = playerInfo:getProperty("SVIPLevel")
        local vipPoints = playerInfo:getProperty("vipPoints")
        
        local vipLevel = VipUtil:call("getVipLevel", vipPoints) + SVIPLevel
        local dict = btn_cfg.dict
        dict.vipLevel = vipLevel

        local lua_path = "game.generalTreasureBox.VipTreasureBoxView"
        -- package.loaded[lua_path] = nil
        local vipBoxView = require(lua_path):create(dict)
        PopupViewController:addPopupInView(vipBoxView, false)
    elseif key == "duke_pay_box" then
        if self.m_data.libao_info then
            LiBaoController.getInstance():callPayment(self.m_data.libao_info.id)
        end
    elseif key == "duke_free_box" then
        utils.requestServer( 'nobility.daily_reward', nil, nil, function ( tbl )
            createTableFlyReward(tbl.rewardArray)
            require("game.Vip.VipDukeMgr").getInstance():setTodayHadClainm()
            self.m_btn1:setEnabled( false )
            self.m_data.btn_cfg.btn_txt = getLang("168524")
            CCCommonUtilsForLua:setButtonTitle(self.m_btn1, self.m_data.btn_cfg.btn_txt)
        end )
    end

end

function VipDukeBoxImpl:setToPriceMode( isPrice )
    self.m_dailyfreeTxt1:setVisible( not isPrice )
    self.m_priceNode:setVisible( isPrice )
end

function VipDukeBoxImpl:getHeight(  )
    local cellHeight = self.m_cellHeight
    if not cellHeight then
        cellHeight = self.m_bg:getContentSize(  ).height + 12
        self.m_cellHeight = cellHeight
    end
    return cellHeight
end

function VipDukeBoxImpl:setData( data )
    self.m_data = data
    local icon_image = data.icon_image
    local txt1 = data.txt1
    local txt2 = data.txt2
    local price_cfg = data.price_cfg
    local btn_cfg = data.btn_cfg

    local headPic = self.m_headPic
    if not headPic then
        headPic = utils.getSafeSprite( icon_image, 'worldBossMail.png' )
        self.m_headPic = headPic

        self.m_headNode:addChild(headPic)
    else
        local sf = utils.getSafeSpriteFrame( icon_image, 'worldBossMail.png' )
        headPic:setSpriteFrame(sf)
    end

    headPic:setScale(string.find(icon_image,"bigSell") and 0.7  or 1)

    if not string.isNilOrEmpty( txt1 ) then
        self.m_pLabelTTF8:setString(txt1)
    end

    local has_price_cfg = not table.isNilOrEmpty( price_cfg )

    repeat
        if not string.isNilOrEmpty( txt2 ) then
            self.m_dailyfreeTxt1:setString(txt2)
            self:setToPriceMode(false)
            break
        end

        self.m_priceRoot:setVisible(has_price_cfg)
        self.m_crossSb:setVisible(has_price_cfg)
        if has_price_cfg then
            local priceComp = self.m_priceComp
            if not priceComp then
                priceComp = utils.getExtendClass( 'arrangeHorrizenCenter' ).create(self.m_priceRoot,6,300,1)
                self.m_priceComp = priceComp
            end

            local num1,num2,coin_icon = unpack(price_cfg)
            self.m_coinTxt1:setString( num1 )
            self.m_coinTxt2:setString( num2 )
            local sf = utils.getSafeSpriteFrame( coin_icon, 'worldBossMail.png' )
            self.m_coin1:setSpriteFrame(sf)
            local sf = utils.getSafeSpriteFrame( coin_icon, 'worldBossMail.png' )
            self.m_coin2:setSpriteFrame(sf)
            local ts = (self.m_coinTxt1:getContentSize(  ).width + 20) / self.m_crossSb:getContentSize(  ).width
            self.m_crossSb:setScale( ts )

            local conis = {{self.m_coin1,cc.size(60,60)},{self.m_coin2,cc.size(60,60)} }

            for _,v in ipairs(conis) do
                local ori_size = v[1]:getContentSize(  )
                local sx,sy = math.min(1,v[2].width / ori_size.width),math.min(1,v[2].height / ori_size.height)
                v[1]:setScaleX(sx)
                v[1]:setScaleY(sy)
                v[1]:setContentSize( ori_size )
            end

            priceComp:refreshLayout()
            self:setToPriceMode(true)
            self.m_crossSb:setPositionX( self.m_priceRoot:getPositionX(  ) +  self.m_coinTxt1:getPositionX(  ))
            break
        end
    until true

    local has_btn_cfg = not table.isNilOrEmpty( btn_cfg )
    if has_btn_cfg then
        local btn_txt = btn_cfg.btn_txt
        CCCommonUtilsForLua:setButtonTitle(self.m_btn1, btn_txt)

        local disable_flag = (not not btn_cfg.disable_flag)
        if btn_cfg.key == "duke_pay_box" then
            disable_flag = disable_flag or not has_price_cfg
        end
        
        self.m_btn1:setEnabled( not disable_flag )
        self:showGiftBoxParticle(not disable_flag)
    end
    self.m_btn1:setVisible( has_btn_cfg )

end

function VipDukeBoxImpl:showGiftBoxParticle(isShow)
    -- if self.m_hadShow then
    --     return
    -- end

    -- self.m_hadShow = true

    self.m_parNode:setScale(0.85)
    local parArr = self.m_parArr
    if not parArr then
        parArr = {}
        for i = 0, 3 do
            local particle = ParticleController:call("createParticle", string.format("PocketNotice_%d", i))
            self.m_parNode:addChild(particle)
            table.insert(parArr,particle)
            particle:setContentSize( cc.size(1000, 1000) )
        end
        self.m_parArr = parArr
    end

    for _,v in ipairs(parArr) do
        local _ = isShow and v:resetSystem() or v:stopSystem()
    end
    -- self.m_parNode:removeAllChildren()
end

function VipDukeBox:ctor( title_name,cell_datas )
    utils.loadCCB(self,'ccbi/VipDukeBox.ccbi')
    self.m_cellArr = {}
    self.m_cell_datas = {}

    self:setTitle(title_name)
    self:refreshCells(cell_datas or {})
end

function VipDukeBox:refreshCells( cell_datas )
    cell_datas = cell_datas or {}
    self.m_cell_datas = cell_datas
    local num1 = #cell_datas
    local num2 = #self.m_cellArr

    for i,v in ipairs(cell_datas) do
        local tn = self.m_cellArr[i]
        if not tn then
            tn = VipDukeBoxImpl:create()

            
            self:addChild(tn)
            self.m_cellArr[i] = tn
        end
        
        local off_y = (num1 - i) * tn:getHeight()
        tn:setPositionY( off_y )

        tn:setVisible( true )
        tn:setData( v )
    end

    for i = num1 + 1,num2 do
        self.m_cellArr[i]:setVisible( false )
    end

    local intro_oriy = self.m_intro_oriy
    if not intro_oriy then
        intro_oriy = self.m_introBg2:getPositionY(  )
        self.m_intro_oriy = intro_oriy
    end

    self.m_introBg2:setVisible( num1 > 0 )
    self.m_introBg2:setPositionY( intro_oriy + num1 * (self.m_cellArr[1] and self.m_cellArr[1]:getHeight() or 0) )
end

function VipDukeBox:setTitle( title_name )
    self.m_introdesc:setString(title_name)
end

function VipDukeBox:getHeight(  )
    local now_num = #self.m_cell_datas
    if now_num == 0 then
        return 0
    end

    return self.m_introBg2:getContentSize(  ).height + 8 + now_num * (self.m_cellArr[1] and self.m_cellArr[1]:getHeight() or 0)
end

return VipDukeBox