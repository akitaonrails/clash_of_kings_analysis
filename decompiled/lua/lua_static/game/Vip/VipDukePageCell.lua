-- @Author: tangwen
-- @Date:   2019-12-19 23:49:33
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-27 19:01:16
local VipDukePageCell = class("VipDukeNodePageCell",cc.TableViewCell)
local cellHeight = 60
local VipDukeNodeCell = Drequire("game.Vip.VipDukeNodeCell")

function VipDukePageCell:create(param,index,viewSize)
    self.m_param = param

    self.m_cellArr = {}
    local findInfo = table.find( param.rewardData, function ( cur )
        return not not cur.package
    end )

    local boxTitle = findInfo and getLang( findInfo.package,getLang( findInfo.nobility ) )
    -- vip 免费宝箱
    local tc = Drequire("game.Vip.VipDukeBox"):create(boxTitle)
    self:addChild(tc,1)
    -- tc:refreshCells({{}})
    tc:setPositionX( 320 )
    self.m_dukeBox = tc

    self.m_originViewSize = viewSize
    --初始化界面
    self.viewSize = clone( viewSize )
    self:setContentSize(self.viewSize)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    self:addChild(scrollView)
    scrollNode = cc.Node:create()
    scrollView:setContainer(scrollNode)
    self.m_scrollView = scrollView
    self.m_container = scrollNode


    self.m_scrollView:setContentSize(self.viewSize)

    -- utils.showALayout( scrollView, viewSize )
    self:refresh(param,index)


    

    return self
end

function VipDukePageCell:adjustScrollViewSize(  )
    local tc = self.m_dukeBox
    if tc then
        local tc_heigth = tc:getHeight()
        self.viewSize.height = self.m_originViewSize.height - tc_heigth
        self.m_scrollView:setPositionY( tc_heigth )
        self.m_scrollView:setViewSize(self.viewSize)
    end
end

function VipDukePageCell:refresh(param,index)
    self.m_param = param

    -- find reward
    local r = {}
    for i,v in ipairs(param.rewardData) do
        -- 作用号
        if v.effect then
            local effect_arr = v.effect --string.splitNSep( v.effect, '|;' )
            local icon_arr = v.icon --string.split( v.icon, '|' )

            -- assert(#effect_arr == #icon_arr,string.format( "effect and icon length not equal %s,%s",#v.effect,#v.icon))

            for j,v1 in ipairs(effect_arr) do
                table.insert(r,{desc=v1,icon=icon_arr[j],update_ = v.update_,new_=v.new_})
            end
        end
    end

    local rewardData = r

    local num1 = #rewardData
    local num2 = #self.m_cellArr

    for i,v in ipairs(rewardData) do
        local tn = self.m_cellArr[i]
        if not tn then
            tn = VipDukeNodeCell:create() 
            self.m_scrollView:addChild(tn)
            self.m_cellArr[i] = tn
        end

        tn:setVisible( true )
        tn:setData( v )
    end

    for i = num1 + 1,num2 do
        self.m_cellArr[i]:setVisible( false )
    end

    -- find package
    local pkgs = {}
    local title_name = nil
    for i,v in ipairs(param.rewardData) do
        if v.package and v.id then
            if not string.isNilOrEmpty( v.pay_package ) then
                local libao_info = param.libao_info
                table.insert(pkgs,{
                    txt1 = getLang( v.pay_package,getLang( v.nobility ) ),
                    txt2 = nil,
                    price_cfg = {libao_info and libao_info.diamondPayBeforeCost ,libao_info and libao_info.diamondPayCost, libao_info and 'diamond.png'},
                    btn_cfg = {btn_txt=getLang("164919"),key='duke_pay_box'},
                    icon_image = v.pay_package_icon .. '.png',
                    libao_info = libao_info
                    -- 'affair_alert.png'
                })
            end

            if not string.isNilOrEmpty( v.free_package ) then
                local had_reward = param.page_all_data.rewardedToday == '1' and param.page_all_data.nowLevel == param.pageData.level
                local disable_flag=(had_reward or
                param.page_all_data.nowLevel == '0' or 
                param.page_all_data.nowLevel ~= param.pageData.level)

                table.insert(pkgs,{
                    txt1 = getLang( v.free_package,getLang( v.nobility ) ),
                    txt2 = getLang("164526",1),
                    icon_image = v.free_package_icon .. '.png',
                    -- 'affair_alert.png',
                    btn_cfg = {btn_txt=had_reward and getLang("168524") or getLang("168522"),key='duke_free_box',
                    disable_flag=disable_flag},

                    dailyReward = param.pageData.dailyReward
                })
            end

            title_name = v.nobility
            break
        end
    end

    if not table.isNilOrEmpty( pkgs ) then
        self.m_dukeBox:refreshCells(pkgs,index)
        if not string.isNilOrEmpty( title_name ) then
            self.m_dukeBox:setTitle(getLang("350473",  getLang( title_name )  ))
        end
    end

    self:adjustScrollViewSize()


    local total_h = 0
    for i,v in ipairs(rewardData) do
        local tn = self.m_cellArr[i]
        total_h = total_h + tn:getHeight()
    end

    total_h = math.max(self.viewSize.height,total_h)
    self.m_scrollView:setContentSize( cc.size(self.viewSize.width,total_h) )

    local prev_y = total_h
    for i,v in ipairs(rewardData) do
        local tn = self.m_cellArr[i]
        prev_y = prev_y - tn:getHeight()
        tn:setPositionY(prev_y)
    end

    local delta_y = self.viewSize.height - total_h
    local ty = self.m_container:getPositionY()
    if delta_y <= 0 then
        self.m_container:setPositionY( delta_y )
    end
end

function VipDukePageCell:setScrollViewEnabled(beEnable)
    self.m_scrollView:setTouchEnabled(beEnable)
end

return VipDukePageCell