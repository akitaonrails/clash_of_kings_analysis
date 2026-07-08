
local superClass = require("game.Vip.VipDetailView")
local VipDetailHasDukeView = class("VipDetailHasDukeView",superClass)

local vipPageCell_super = superClass.class_vipPageCell
local vipPageCell = class("VipDetailHasDukeViewPageCell",vipPageCell_super)

-- local cellHeight = 60
local cellHeight = 60
function vipPageCell:create(param)
    self.m_param = param
    -- vip 免费宝箱
    local tc = require("game.Vip.VipDukeBox"):create("abcd")
    self:addChild(tc,1)
    -- tc:refreshCells({{}})
    tc:setPositionX( 320 )
    self.m_dukeBox = tc

    local tc_heigth = tc:getHeight() --100
    --初始化界面
    self.viewSize = clone( param.viewSize)
    -- utils.dump( self.viewSize, 'self.viewSize before,,,,' .. tostring(self) )
    -- self.viewSize.height = self.viewSize.height - tc_heigth
    -- utils.dump( self.viewSize, 'self.viewSize after,,,,' .. tostring(self) )


    self:setContentSize(param.viewSize)
    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.viewSize)
    scrollView:setDirection(kCCScrollViewDirectionVertical)
    -- scrollView:setPositionY( tc_heigth )
    self:addChild(scrollView)
    scrollNode = cc.Node:create()
    scrollView:setContainer(scrollNode)
    self.m_scrollView = scrollView
    self.m_container = scrollNode
    self.vipStoreState = CCCommonUtilsForLua:isFunOpenByKey("svip_shop")
    self:refresh(param)
    return self
end

function vipPageCell:adjustScrollViewSize(  )
    local tc = self.m_dukeBox
    if tc then
        local tc_heigth = tc:getHeight()
        self.viewSize.height = self.m_param.viewSize.height - tc_heigth
        self.m_scrollView:setPositionY( tc_heigth )
        self.m_scrollView:setViewSize(self.viewSize)
    end
end

function vipPageCell:refresh(param)
    -- utils.dump( param, "vipPageCell:refresh,,,," )
    self.vipIndex = param.index
    self.m_container:removeAllChildren()

    local itemID = tostring(7000+self.vipIndex - 1)
    local displayId = "7090"
    if self.vipIndex > 10 then
        displayId = "7099"
    end
    local XMLDisplay = CCCommonUtilsForLua:getPropById(displayId, "display")
    local tbl = string.split(XMLDisplay, "|")
    -- dump(tbl, "vipPageCell XMLDisplay is: ")
    local vipCell = Drequire("game.Vip.VipDetailHasDukeCell")
    -- local vipCell = require("game.Vip.VipDetailCell")

    local baseNode = cc.Node:create()
    local xn = 0
    local yn = 1
    local height = 0
    --新服攻打玩家收益限制开关
    local resource_plunder_limit = CCCommonUtilsForLua:call("isFunOpenByKey", "resource_plunder_limit")
    if (not resource_plunder_limit) then
        local t = {}
        for i, key in pairs(tbl) do
            if key == "wood_limit" or key == "food_limit" or key == "iron_limit" or key == "silver_limit" then
                
            else
                t[#t + 1] = key
            end
        end
        tbl = t
    end
    
    local has_gift_box = false
    for i, key in pairs(tbl) do
        local vipValStr = CCCommonUtilsForLua:getPropById(itemID, key)

        -- if key == "gift_box" then
        --     dump(" key is: gift_box ~")
        --     key = "vip_store"
        -- end
        if vipValStr == "0" or vipValStr == "" then
        elseif key == "vip_store" then
            -- 不显示商店
        else
            local cell = vipCell.new({
                index = self.vipIndex,
                itemID = itemID,
                key = key
                })

            baseNode:addChild(cell)
            local x = 10
            -- if xn == 1 and false then
            --     x = self.viewSize.width*0.5
            -- elseif xn == 0 or true then
            --     height = height + cellHeight
            -- end
            
            -- xn = xn+1
            -- if xn == 2 then
            --     -- yn = yn + 1
            --     xn = 0
            -- end

            if key == "gift_box" then
                has_gift_box = true
                cell:setVisible( false )
                local parse_result = cell:getParseResult()
                -- utils.dump( parse_result, 'parse_result is,,,,' )
                if not table.isNilOrEmpty( parse_result ) then
                    local dict = {
                        vipIndex = self.vipIndex,
                        vipDes = parse_result.vipDesId,
                    }
                    self.m_dukeBox:refreshCells({{icon_image=parse_result.pic,txt1=parse_result.des,txt2=getLang("164526",1),
                        btn_cfg={key='vip_free_box',btn_txt=getLang("168522"),dict=dict}}})

                    self.m_dukeBox:setTitle(parse_result.des)
                end
            else
                height = height + cellHeight
                cell:setPosition(cc.p(x, 0 - height))
            end

        end
    end

    if not has_gift_box and self.m_dukeBox then
        cclog('no has_gift_box,,,,')
        self.m_dukeBox:refreshCells({})
    end

    self:adjustScrollViewSize()
    self.m_container:addChild(baseNode)
    -- local height = cellHeight * yn
    baseNode:setPositionY(height)
    self.m_scrollView:setContentSize(cc.size(self.viewSize.width, height))
    self.scrollviewTouch = true
    if self.viewSize.height >= height then
        self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
        self.m_scrollView:setTouchEnabled(false)
        self.scrollviewTouch = false
    else
        self.m_scrollView:setContentOffset(cc.p(0, self.viewSize.height - height))
        self.m_scrollView:setTouchEnabled(true)
    end

end

function VipDetailHasDukeView:create()
	local view = VipDetailHasDukeView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function VipDetailHasDukeView:initView()
    if superClass.initView(self) then

        self:getMgrIns():tryRequestDukeInfo()

        self:hideOldUI()

        self:findout_vip_uis()
        self:setSwitch()

        local staticTextArr = {
            {self.m_intosvipshopTxt,"9440136"},
        }

        for _,v in ipairs(staticTextArr) do
            v[1]:setString(getLang(v[2]))
        end

        return true
    end

    return false
end

function VipDetailHasDukeView:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.Vip.VipDukeMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function VipDetailHasDukeView:getCCBI(  )
    return "ccbi/Lua_VipDetailHasDukeView.ccbi"
end

-- 找出原vip系统 可切换的结点
function VipDetailHasDukeView:findout_vip_uis(  )
    self.m_page_uis = {{
        {node=self.m_midNode},
        {node=self.m_cd_state},
    },{}}
end

function VipDetailHasDukeView:hideOldUI(  )
    local old_uis = {
        "m_levelListNode",
        -- "m_cd_state",
        "m_downPageNode",
        "m_svipline1",
        "m_svipline2",
        "m_svipspr1",
    }

    for _,v in ipairs(old_uis) do
        self[v]:setVisible( false )
    end
end

function VipDetailHasDukeView:getPageCellClass(  )
    return vipPageCell
end

function VipDetailHasDukeView:setSwitch(  )
    local touchGroup = self.m_touchGroup
    if not touchGroup then
        local names = {self:isSvip() and "SVIP" or "VIP",getLang( "350458" )}
        self.m_switchNames = names
        local sw = self.ccbNode:getContentSize().width
        local bw = sw / #names
        
        touchGroup = require("utils.switchBtnGroup").create({btn_names=names,
            size_cfg={sw,67,bw}},handler(self,self.toggleIdx))
        self.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
    end
end

function VipDetailHasDukeView:toggleIdx( idx )

    -- svip == 10 才开启
    if idx == 2 then
        -- test code
        if self.SVIPLevel < 10 then
            CCCommonUtilsForLua:call("flyHint", "", "", 'need svip >= 10')
            self.m_touchGroup:highLight(1)
            return
        end

        if table.isNilOrEmpty(self:getMgrIns():getNobilityData()) then
            self:getMgrIns():tryRequestDukeInfo()
            CCCommonUtilsForLua:call("flyHint", "", "", "requesting data")
            self.m_touchGroup:highLight(1)
            return
        end
    end

    if idx == 2 then
        if table.isNilOrEmpty( self.m_page_uis[2] ) then
            local tNode = Drequire("game.Vip.VipDukeNode"):create(self.m_listNode:getContentSize(  ))
            local pa = self.m_midNode:getParent( )
            local px,py = self.m_midNode:getPosition(  )
            tNode:setPosition( cc.p(px,py) )
            pa:addChild(tNode)

            table.insert(self.m_page_uis[2],{node=tNode})
        end
    end

    if self.m_tableViewList then
        self.m_tableViewList:setTableTouchEnabled( idx == 1)
    end

    for i,v in ipairs(self.m_page_uis) do
        local vFlag = idx == i
        for _,v1 in ipairs(v) do
            v1.node:setVisible( vFlag )
        end
    end
end

function VipDetailHasDukeView:getTableViewClassName(  )
    return "game.utility.TableViewPage"
end

function VipDetailHasDukeView:setPrivateTitle( vip_name )
    self.m_introDesc:setString(getLang("350476",vip_name))
end

function VipDetailHasDukeView:onEnter(  )
    superClass.onEnter(self)

    local arrowIns = self.m_arrowIns
    if not arrowIns then
        arrowIns = utils.getExtendClass( 'pageViewArrow' ):create(self.m_tableViewList,{self.m_arrowLeft,self.m_arrowRight})
        self.m_arrowIns = arrowIns
    end
    
end

function VipDetailHasDukeView:getTitleName( isSvip )
    return getLang( "350457" )
end

function VipDetailHasDukeView:onIntoSvipShopClick( pSender )
    cclog("onIntoSvipShopClick,,,,")
    if self.m_vipType == 2 then
        local view = Drequire("game.Vip.VipStoreView"):create()
        PopupViewController:addPopupInView(view)
    else
        CCCommonUtilsForLua:call("flyHint", "", "", 'need SVIP >=1')
    end
end

return VipDetailHasDukeView
