import { Body, Controller, Post } from "@nestjs/common";
import { AdminService } from "./admin.service";

@Controller("admin")
export class AdminController {
  constructor(private readonly admin: AdminService) {}

  @Post("release")
  release(@Body() dto: { dealIdOnChain: number }) {
    return this.admin.release(dto.dealIdOnChain);
  }

  @Post("refund")
  refund(@Body() dto: { dealIdOnChain: number }) {
    return this.admin.refund(dto.dealIdOnChain);
  }
}
